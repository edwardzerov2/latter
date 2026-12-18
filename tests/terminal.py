"""Run Snake in a private Linux PTY and check terminal cleanup."""
import errno
import os
import pty
import select
import signal
import termios
import time


def verify(key):
    # Synchronize before exec so we see the original settings before stty.
    read_fd, write_fd = os.pipe()
    pid, master = pty.fork()
    if not pid:
        os.close(write_fd)
        os.read(read_fd, 1)
        os.close(read_fd)
        os.execl('./examples/play-snake', 'play-snake')
    os.close(read_fd)
    original = termios.tcgetattr(master)
    os.close(write_fd)
    transcript = bytearray()
    sent = False
    complete = False
    try:
        deadline = time.monotonic() + 8
        while time.monotonic() < deadline:
            if select.select([master], [], [], 0.1)[0]:
                try:
                    block = os.read(master, 4096)
                except OSError as exc:
                    if exc.errno != errno.EIO:
                        raise
                    block = b''
                if not block:
                    break
                transcript.extend(block)
            if not sent and transcript.count(b'WASD') >= 2:
                flags = termios.tcgetattr(master)[3]
                assert not flags & (termios.ECHO | termios.ICANON)
                os.write(master, key)
                sent = True
        else:
            raise TimeoutError('O jogo não encerrou a sessão PTY.')
        _, status = os.waitpid(pid, 0)
        complete = True
        assert sent, transcript[-500:]
        assert os.waitstatus_to_exitcode(status) == (0 if key == b'q' else 130)
        assert termios.tcgetattr(master) == original
        assert b'\x1b[?25h\x1b[?1049l' in transcript
    finally:
        if not complete:
            try:
                os.killpg(pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            os.waitpid(pid, 0)
        os.close(master)


if __name__ == '__main__':
    verify(b'q')
    verify(b'\x03')
    print('Terminal restaurado após Q e Ctrl+C.')
