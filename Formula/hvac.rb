class Hvac < Formula
  desc "HashiCorp Vault and OpenBao API client for the Python of Homebrew's ansible"
  homepage "https://github.com/hvac/hvac"
  url "https://files.pythonhosted.org/packages/e2/57/b46c397fb3842cfb02a44609aa834c887f38dd75f290c2fc5a34da4b2fee/hvac-2.4.0.tar.gz"
  sha256 "e0056ad9064e7923e874e6769015b032580b639e29246f5ab1044f7959c1c7e0"
  license "Apache-2.0"

  depends_on "ansible" => :test
  depends_on "python@3.15"

  resource "poetry-core" do
    url "https://files.pythonhosted.org/packages/42/b5/50f1fda26c4fe5b1d6ce5cdf0391bdfa1ca12fdcb8ad68344d5cf678fc90/poetry_core-2.5.0.tar.gz"
    sha256 "81d04c9253b19d0604718268d781867c8f7b2128e5b25bbf1e84141eec6b89c4"
  end

  def install
    backend = buildpath/"build-backend"
    resource("poetry-core").stage do
      system python3, "-m", "pip", "install", *std_pip_args(prefix: false), "--target=#{backend}", "."
    end
    ENV.prepend_path "PYTHONPATH", backend
    system python3, "-m", "pip", "install", *std_pip_args, "."
  end

  def caveats
    <<~EOS
      hvac is installed without its dependencies, for Homebrew's ansible, whose
      virtualenv supplies them. Homebrew's own python3 cannot import it alone.
    EOS
  end

  test do
    ansible_python = formula_opt_libexec("ansible")/"bin/python"
    script = "import importlib.metadata as m, os, hvac; " \
             "print(m.version('hvac'), os.path.realpath(hvac.__file__)); " \
             "hvac.Client(url='http://127.0.0.1:8200')"
    found_version, found_path = shell_output("#{ansible_python} -c \"#{script}\"").split
    assert_equal version.to_s, found_version
    assert_match(/\A#{Regexp.escape(prefix.realpath.to_s)}/, found_path)
  end
end
