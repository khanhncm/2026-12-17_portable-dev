$env:DOTNET_ROLL_FORWARD = 'Major'
pushd F:\ue\tool\2.fmodel\FModel
try {
  ./FModel.exe
} finally {
  popd
}
