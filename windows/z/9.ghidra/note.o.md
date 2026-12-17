# install
zplan use ps1 to always download and install latest ghidra 
zplan at z/9.ghidra . write 1.install.ps1 at vet to always download the latest ghidra to slop/install . check the archive file exist to skip download , then flat extract to slop/install/latest

# activate
zplan write ps1 to activate ghidra
zplan at z 9.ghidra vet, write  2.activate.ps1 to permanently env path ghidra headless for user me
