{ lib, python3Packages, fetchurl }:

python3Packages.buildPythonApplication rec {
  pname = "mc-recup-inventaire";
  version = "1.1.0";
  pyproject = true;

  src = fetchurl {
    url = "https://github.com/glime32/mc-recup-inventaire/releases/download/v${version}/mc-recup-inventaire-${version}.tar.gz";
    sha256 = "@SHA256@";
  };

  build-system = [ python3Packages.setuptools ];

  checkPhase = ''
    python tests.py
  '';

  meta = {
    description = "Get your inventory back from a Minecraft server backup";
    homepage = "https://github.com/glime32/mc-recup-inventaire";
    license = lib.licenses.mit;
    mainProgram = "mc-recup-inventaire";
  };
}
