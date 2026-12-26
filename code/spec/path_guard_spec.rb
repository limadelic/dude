require 'fileutils'
require 'tmpdir'

RSpec.describe Spec::PathGuard do
  let(:home) { Dir.mktmpdir }
  let(:zsh_env) { { 'HOME' => home, 'ZDOTDIR' => home } }

  def false_bin(names)
    dir = Dir.mktmpdir
    names.each { |name| write_false(dir, name) }
    dir
  end

  def write_false(dir, name)
    path = File.join(dir, name)
    File.write(path, Spec::PathGuard::FALSE)
    File.chmod(0o755, path)
  end

  def with_path(dir)
    zsh_env.merge('PATH' => "#{dir}:/usr/bin:/bin")
  end

  def zshrc(path)
    File.write(File.join(home, '.zshrc'), "export PATH=\"#{path}\"\n")
  end

  def tree_with(line)
    root = Dir.mktmpdir
    FileUtils.mkdir_p(File.join(root, 'lib'))
    File.write(File.join(root, 'lib', 'run.rb'), "#{line}\n")
    root
  end

  it 'passes when all four names resolve to the false files' do
    dir = false_bin(Spec::PathGuard::NAMES)
    expect(Spec::PathGuard.check([dir], with_path(dir)))
      .to eq(Spec::PathGuard::NAMES)
  end

  it 'passes a name that resolves to a test stub in an allowed folder' do
    dir = false_bin(Spec::PathGuard::NAMES)
    stubs = false_bin(%w[claude])
    env = zsh_env.merge('PATH' => "#{stubs}:#{dir}:/usr/bin:/bin")
    expect(Spec::PathGuard.check([stubs, dir], env))
      .to eq(Spec::PathGuard::NAMES)
  end

  it 'installs the false bin first in the process PATH' do
    expect(ENV.fetch('PATH').split(':').first).to eq(Spec::PathGuard.dir)
  end

  Spec::PathGuard::NAMES.each do |name|
    it "refuses when #{name} is not the false file" do
      dir = false_bin(Spec::PathGuard::NAMES - [name])
      expect_abort(/process runs #{name} from/) do
        Spec::PathGuard.process_check([dir], with_path(dir))
      end
    end
  end

  it 'refuses when the login shell resolves a name outside the false bin' do
    dir = false_bin(Spec::PathGuard::NAMES)
    File.write(File.join(home, '.zshrc'), "export PATH=\"/usr/bin:/bin\"\n")
    expect_abort(/zsh runs open from \/usr\/bin\/open/) do
      Spec::PathGuard.check([dir], with_path(dir))
    end
  end

  it 'refuses a plain zsh that finds the real open' do
    dir = false_bin(Spec::PathGuard::NAMES)
    File.write(File.join(home, '.zshenv'), "export PATH=\"/usr/bin:/bin\"\n")
    expect_abort(/zsh runs open from \/usr\/bin\/open/) do
      Spec::PathGuard.check([dir], with_path(dir), %w[-c])
    end
  end

  it 'lists a full path to a guarded command' do
    root = tree_with(%w[/usr/bin open].join('/'))
    hits = Spec::PathScan.hits(root)
    expect(hits.size).to eq(1)
    expect(hits.first).to include('lib/run.rb')
  end

  it 'lists a full path to xdg-open' do
    root = tree_with(%w[/usr/bin xdg-open].join('/'))
    hits = Spec::PathScan.hits(root)
    expect(hits.size).to eq(1)
    expect(hits.first).to include('lib/run.rb')
  end

  it 'finds no full path in a tree without one' do
    root = tree_with("system('open', url)")
    expect(Spec::PathScan.hits(root)).to eq([])
  end

  it 'refuses a run when the code has a full path' do
    allow(Spec::PathScan).to receive(:hits).and_return(['lib/run.rb: full'])
    expect_abort(/full path to a guarded command/) do
      Spec::PathGuard.scan
    end
  end

  it 'drops every folder with a claude, real or false' do
    real = false_bin(%w[claude])
    folders = [real, Spec::PathGuard.claude_dir, Spec::PathGuard.dir]
    expect(Spec::PathGuard.drop_claude(folders)).to eq([Spec::PathGuard.dir])
  end

  it 'accepts a login shell that puts the false bin and stubs first' do
    bin = false_bin(Spec::PathGuard::NAMES)
    zshrc("#{bin}:/usr/bin:/bin")
    expect { Spec::PathGuard.shell_check(bin, home) }.not_to raise_error
  end

  it 'refuses a login shell that resets PATH to the real folders' do
    bin = false_bin(Spec::PathGuard::NAMES)
    zshrc('/usr/bin:/bin')
    expect_abort(/zsh runs open from \/usr\/bin\/open/) do
      Spec::PathGuard.shell_check(bin, home)
    end
  end

  it 'accepts that claude is not found in the no claude mode' do
    zshrc("#{Spec::PathGuard.dir}:/usr/bin:/bin")
    expect { Spec::PathGuard.shell_check_without_claude(home) }
      .not_to raise_error
  end

  it 'accepts a stub folder in the no claude mode' do
    stub = false_bin(Spec::PathGuard::NAMES - %w[claude])
    zshrc("#{stub}:#{Spec::PathGuard.dir}:/usr/bin:/bin")
    expect { Spec::PathGuard.shell_check_without_claude(home, stub) }
      .not_to raise_error
  end

  it 'refuses a real claude left in the PATH in the no claude mode' do
    real = false_bin(%w[claude])
    zshrc("#{real}:#{Spec::PathGuard.dir}:/usr/bin:/bin")
    expect_abort(/zsh runs claude from .*claude, not nothing/) do
      Spec::PathGuard.shell_check_without_claude(home)
    end
  end

  it 'looks up all four names in one shell call' do
    bin = false_bin(Spec::PathGuard::NAMES)
    shape_rc(home, bin, rand.to_s)
    expect(Open3).to receive(:capture3).once.and_call_original
    Spec::PathGuard.shell_check(bin, home)
  end

  it 'does not look up again for the same zshrc text' do
    bin = false_bin(Spec::PathGuard::NAMES)
    zshrc("#{bin}:/usr/bin:/bin")
    Spec::PathGuard.shell_check(bin, home)
    expect(Open3).not_to receive(:capture3)
    Spec::PathGuard.shell_check(bin, home)
  end
  def shape_rc(home, bin, mark)
    path = "export PATH=\"#{bin}:/usr/bin:/bin\""
    File.write(File.join(home, '.zshrc'), "# #{mark}\n#{path}\n")
  end

  it 'looks up once for two scenarios with the same zshrc shape' do
    mark = rand.to_s
    first = false_bin(Spec::PathGuard::NAMES)
    second = false_bin(Spec::PathGuard::NAMES)
    other = Dir.mktmpdir
    shape_rc(home, first, mark)
    expect(Open3).to receive(:capture3).once.and_call_original
    Spec::PathGuard.shell_check(first, home)
    shape_rc(other, second, mark)
    expect { Spec::PathGuard.shell_check(second, other) }.not_to raise_error
  end

  it 'looks up again for a different zshrc shape' do
    first = false_bin(Spec::PathGuard::NAMES)
    shape_rc(home, first, rand.to_s)
    Spec::PathGuard.shell_check(first, home)
    shape_rc(home, first, rand.to_s)
    expect(Open3).to receive(:capture3).once.and_call_original
    Spec::PathGuard.shell_check(first, home)
  end

  it 'refuses a zshrc that puts a real folder first' do
    bin = false_bin(Spec::PathGuard::NAMES)
    real = false_bin(Spec::PathGuard::NAMES)
    shape_rc(home, bin, rand.to_s)
    Spec::PathGuard.shell_check(bin, home)
    zshrc("#{real}:#{bin}:/usr/bin:/bin")
    expect_abort(/zsh runs open from/) do
      Spec::PathGuard.shell_check(bin, home)
    end
  end

  it 'looks up again when the PATH given to zsh changes' do
    dir = false_bin(Spec::PathGuard::NAMES)
    Spec::PathGuard.check([dir], with_path(dir))
    other = false_bin(Spec::PathGuard::NAMES - %w[open])
    expect_abort(/zsh runs open from/) do
      Spec::PathGuard.check([dir], with_path(other))
    end
  end
end
