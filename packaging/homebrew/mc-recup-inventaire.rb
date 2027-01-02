class McRecupInventaire < Formula
  include Language::Python::Virtualenv

  desc "Get your inventory back from a Minecraft server backup"
  homepage "https://github.com/glime32/mc-recup-inventaire"
  url "https://github.com/glime32/mc-recup-inventaire/releases/download/v1.1.0/mc-recup-inventaire-1.1.0.tar.gz"
  sha256 "131a41fa9c7f9bbc54f933372c7e4e6f299853e22764346b7377b63354195760"
  license "MIT"

  depends_on "python@3.14"

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match "--archive", shell_output("#{bin}/mc-recup-inventaire --help")
  end
end
