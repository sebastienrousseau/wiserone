# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT

class Wiserone < Formula
  desc "Daily quote CLI and pure-Rust HTML renderer matching wiserone.com"
  homepage "https://wiserone.com"
  url "https://github.com/sebastienrousseau/wiserone/archive/refs/tags/v0.0.25.tar.gz"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/sebastienrousseau/wiserone.git", branch: "main"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args(path: ".")
    system "cargo", "run", "--locked", "--example", "gen_assets", "--", "target/assets"
    man1.install Dir["target/assets/man/*.1"]
    bash_completion.install "target/assets/completions/wiserone.bash" => "wiserone"
    zsh_completion.install "target/assets/completions/_wiserone"
    fish_completion.install "target/assets/completions/wiserone.fish"
    pkgshare.install "_layouts", "quotes"
  end

  test do
    cp_r pkgshare/"_layouts", testpath/"_layouts"
    cp_r pkgshare/"quotes", testpath/"quotes"
    assert_match version.to_s, shell_output("#{bin}/wiserone --version")
    system bin/"wiserone", "daily", "quotes/quotes.json"
    assert_predicate testpath/"docs/index.html", :exist?
    assert_predicate testpath/"docs/sitemap.xml", :exist?
  end
end
