require "minitest/autorun"
require "open3"
require "fileutils"
require "rbconfig"

DIR = "/tmp/quijote.arana/spec"
FAKE = "#{DIR}/fake"
ARGS = "#{DIR}/args"
LAUNCHER = File.join(__dir__, "chrome.rb")
BASE = %w[--port 9222 --size 800x600 --url https://example.com]
REFUSED = [
  BASE + ["--headless=false"],
  BASE + ["--headless=old"],
  BASE + ["--user-data-dir=/tmp/x"],
  BASE + ["--no-headless"],
  BASE + ["extra"],
  %w[--port=9222 --size 800x600 --url https://example.com],
  %w[--port 9222 --port 9223 --size 800x600 --url https://example.com],
  %w[--port abc --size 800x600 --url https://example.com],
  %w[--port 9222 --size 800 --url https://example.com],
  %w[--port 9222 --size 800x600 --url javascript:alert(1)]
]

FileUtils.mkdir_p(DIR)
File.write(FAKE, "#!/bin/sh\nprintf '%s\\n' \"$@\" > #{ARGS}\n")
File.chmod(0755, FAKE)

def launch(*args, env: {})
  Open3.capture3({"ARANA_CHROME_FAKE" => FAKE}.merge(env), RbConfig.ruby, LAUNCHER, *args)
end

def profile?(f)
  return false unless f.start_with?("/tmp/quijote.arana/")
  dir = File.dirname(f)
  until dir == "/tmp/quijote.arana"
    return true if File.basename(dir) == "Extensions" || File.exist?(File.join(dir, "Local State")) || File.directory?(File.join(dir, "Default"))
    dir = File.dirname(dir)
  end
  false
end

def recorded
  50.times do
    text = File.read(ARGS)
    return text.split("\n") unless text.empty?
    sleep 0.1
  end
  []
end

class ChromeSpec < Minitest::Test
  def setup
    File.write(ARGS, "")
  end

  def test_start_uses_headless_new_and_own_profile
    out, _, status = launch(*BASE)
    assert status.success?
    assert_match(/\A\d+\n\z/, out)
    args = recorded
    assert_includes args, "--headless=new"
    assert_includes args, "--user-data-dir=/tmp/quijote.arana/profile"
    assert_includes args, "--window-size=800,600"
  end

  def test_window_requests_are_refused
    REFUSED.each do |argv|
      out, _, status = launch(*argv)
      refute status.success?, argv.join(" ")
      assert_equal "refused", out.strip
      assert_equal "", File.read(ARGS), argv.join(" ")
    end
  end

  def test_bad_fake_aborts
    ["/bin/ls", "", "#{DIR}/missing"].each do |fake|
      _, _, status = launch(*BASE, env: {"ARANA_CHROME_FAKE" => fake})
      refute status.success?, fake
    end
    assert_equal "", File.read(ARGS)
  end

  def test_other_shebang_script_in_spec_dir_is_refused_and_not_run
    other = "#{DIR}/other"
    File.write(other, "#!/bin/sh\nprintf 'ran' > #{ARGS}\n")
    File.chmod(0755, other)
    _, _, status = launch(*BASE, env: {"ARANA_CHROME_FAKE" => other})
    refute status.success?
    assert_equal "", File.read(ARGS)
  end

  def test_no_real_browser_in_old_scripts
    pattern = /open -n?a\b|Google Chrome|chromium|chrome-launcher|puppeteer|playwright|headless:\s*false/
    skip_names = %w[chrome.rb chrome_spec.rb]
    files = Dir.glob(["/Users/mike/dude/silos/arana/**/*.{mjs,js,cjs,rb,sh,zsh}", "/tmp/quijote.arana/**/*.{mjs,js,cjs,rb,sh,zsh}"])
      .select { |f| File.file?(f) }
      .reject { |f| f =~ %r{/node_modules/|/profile[^/]*/} || skip_names.include?(File.basename(f)) || f.start_with?("#{DIR}/") || profile?(f) }
    hits = files.flat_map do |f|
      File.readlines(f).each_with_index.filter_map { |line, i| "#{f}:#{i + 1}: #{line.strip[0, 160]}" if line =~ pattern }
    end
    assert_empty hits, hits.join("\n")
  end
end
