$env:DOTNET_ROLL_FORWARD = 'Major'
pushd F:/ue-mod/tool/FModel/old
try {
  ./FModel.exe
} finally {
  popd
}
