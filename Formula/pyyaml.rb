class Pyyaml < Formula
  desc "YAML parser and emitter for Homebrew's Python"
  homepage "https://github.com/yaml/pyyaml"
  url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
  sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  license "MIT"

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  def install
    # 0 leaves out the libyaml extension, which needs Cython to build.
    ENV["PYYAML_FORCE_LIBYAML"] = "0"
    system python3, "-m", "pip", "install", *std_pip_args, "."
  end

  test do
    script = "import importlib.metadata as m, os, yaml; " \
             "print(m.version('PyYAML'), os.path.realpath(yaml.__file__), " \
             "yaml.safe_load('answer: 42')['answer'])"
    found_version, found_path, answer = shell_output("#{python3} -c \"#{script}\"").split
    assert_equal version.to_s, found_version
    assert_match(/\A#{Regexp.escape(prefix.realpath.to_s)}/, found_path)
    assert_equal "42", answer
  end
end
