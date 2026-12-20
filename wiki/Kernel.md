# Kernel e alvo UEFI

O repositório [latter-os](https://github.com/edwardzerov2/latter-os) usa programas `Dear Kernel,` para o terminal e exemplos de aplicações. Os testes e limites de hardware ficam documentados no próprio repositório do sistema.

## Caminho de boot

1. UEFI inicia `BOOTX64.EFI` e fornece console e acesso ao volume.
2. O terminal carrega o Snake pelo filesystem UEFI.
3. `boot` encerra os serviços UEFI e entra no kernel nativo.
4. O modo `lab` inicializa drivers experimentais para a VM QEMU.

No modo `lab`, o driver UHCI atende teclado USB e Mass Storage; o roundtrip FAT32 de `LATTER.DAT` é um primeiro teste de armazenamento nativo. Ainda não existe uma API geral de arquivos nem carregamento nativo de aplicações. Consulte o [roadmap do sistema](https://github.com/edwardzerov2/latter-os/blob/main/docs/roadmap.md) antes de depender dessas funções.

Para compilar o alvo Kernel, use `make stage1`; para validar sua entrada e o conjunto de testes, `make test-all`.
