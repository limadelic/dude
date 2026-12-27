require 'fileutils'
require 'tmpdir'

RSpec.describe Spec::Path::Guard do
  let(:home) { Dir.mktmpdir }
  let(:zsh_env) { { 'HOME' => home, 'ZDOTDIR' => home } }

  def false_bin(names)
    dir = Dir.mktmpdir
    names.each { |name| write_false(dir, name) }
    dir
  end

  def write_false(dir, name)
    path = File.join(dir, name)
    File.write(path, Spec::Path::Guard::FALSE)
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
    dir = false_bin(Spec::Path::Guard::NAMES)
    expect(Spec::Path::Guard.check([dir], with_path(dir)))
      .to eq(Spec::Path::Guard::NAMES)
  end

  it 'passes a name that resolves to a test stub in an allowed folder' do
    dir = false_bin(Spec::Path::Guard::NAMES)
    stubs = false_bin(%w[claude])
    env = zsh_env.merge('PATH' => "#{stubs}:#{dir}:/usr/bin:/bin")
    expect(Spec::Path::Guard.check([stubs, dir], env))
      .to eq(Spec::Path::Guard::NAMES)
  end

  it 'skips the zsh probes when there is no zsh' do
    allow(Spec::Path::Guard).to receive(:zsh?).and_return(false)
    expect(Spec::Path::Guard).not_to receive(:check)
    Spec::Path::Guard.check_shells
  end

  it 'removes the made-up folders of a run' do
    folder = Dir.mktmpdir
    Spec::Path::Guard.remove([folder])
    expect(File.exist?(folder)).to be false
  end

  it 'passes a login shell that finds the false open first' do
    bin = false_bin(Spec::Path::Guard::NAMES)
    zshrc("#{bin}:/usr/bin:/bin")
    expect { Spec::OpenCheck.run([bin], zsh_env, %w[-lic]) }.not_to raise_error
  end

  it 'stops a login shell that finds the real open first' do
    bin = false_bin(Spec::Path::Guard::NAMES)
    zshrc("/usr/bin:#{bin}:/bin")
    expect { Spec::OpenCheck.run([bin], zsh_env, %w[-lic]) }
      .to raise_error(/zsh runs open from \/usr\/bin\/open/)
  end

  it 'installs the false bin first in the process PATH' do
    expect(ENV.fetch('PATH').split(':').first).to eq(Spec::Path::Guard.dir)
  end

  Spec::Path::Guard::NAMES.each do |name|
    it "refuses when #{name} is not the false file" do
      dir = false_bin(Spec::Path::Guard::NAMES - [name])
      expect_abort(/process runs #{name} from/) do
        Spec::Path::Guard.process_check([dir], with_path(dir))
      end
    end
  end

  it 'refuses when the login shell resolves a name outside the false bin' do
    dir = false_bin(Spec::Path::Guard::NAMES)
    File.write(File.join(home, '.zshrc'), "export PATH=\"/usr/bin:/bin\"\n")
    expect_abort(/zsh runs open from \/usr\/bin\/open/) do
      Spec::Path::Guard.check([dir], with_path(dir))
    end
  end

  it 'refuses a plain zsh that finds the real open' do
    dir = false_bin(Spec::Path::Guard::NAMES)
    File.write(File.join(home, '.zshenv'), "export PATH=\"/usr/bin:/bin\"\n")
    expect_abort(/zsh runs open from \/usr\/bin\/open/) do
      Spec::Path::Guard.check([dir], with_path(dir), %w[-c])
    end
  end

  it 'lists a full path to a guarded command' do
    root = tree_with(%w[/usr/bin open].join('/'))
    hits = Spec::Path::Scan.hits(root)
    expect(hits.size).to eq(1)
    expect(hits.first).to include('lib/run.rb')
  end

  it 'lists a full path to xdg-open' do
    root = tree_with(%w[/usr/bin xdg-open].join('/'))
    hits = Spec::Path::Scan.hits(root)
    expect(hits.size).to eq(1)
    expect(hits.first).to include('lib/run.rb')
  end

  it 'finds no full path in a tree without one' do
    root = tree_with("system('open', url)")
    expect(Spec::Path::Scan.hits(root)).to eq([])
  end

  it 'refuses a run when the code has a full path' do
    allow(Spec::Path::Scan).to receive(:hits).and_return(['lib/run.rb: full'])
    expect_abort(/full path to a guarded command/) do
      Spec::Path::Guard.scan
    end
  end

  it 'accepts a login shell that puts the false bin and stubs first' do
    bin = false_bin(Spec::Path::Guard::NAMES)
    zshrc("#{bin}:/usr/bin:/bin")
    expect { Spec::Path::Guard.shell_check(bin, home) }.not_to raise_error
  end

  it 'refuses a login shell that resets PATH to the real folders' do
    bin = false_bin(Spec::Path::Guard::NAMES)
    zshrc('/usr/bin:/bin')
    expect_abort(/zsh runs open from \/usr\/bin\/open/) do
      Spec::Path::Guard.shell_check(bin, home)
    end
  end

  it 'looks up all four names in one shell call' do
    bin = false_bin(Spec::Path::Guard::NAMES)
    shape_rc(home, bin, rand.to_s)
    expect(Open3).to receive(:capture3).once.and_call_original
    Spec::Path::Guard.shell_check(bin, home)
  end

  it 'does not look up again for the same zshrc text' do
    bin = false_bin(Spec::Path::Guard::NAMES)
    zshrc("#{bin}:/usr/bin:/bin")
    Spec::Path::Guard.shell_check(bin, home)
    expect(Open3).not_to receive(:capture3)
    Spec::Path::Guard.shell_check(bin, home)
  end
  def shape_rc(home, bin, mark)
    path = "export PATH=\"#{bin}:/usr/bin:/bin\""
    File.write(File.join(home, '.zshrc'), "# #{mark}\n#{path}\n")
  end

  it 'looks up once for two scenarios with the same zshrc shape' do
    mark = rand.to_s
    first = false_bin(Spec::Path::Guard::NAMES)
    second = false_bin(Spec::Path::Guard::NAMES)
    other = Dir.mktmpdir
    shape_rc(home, first, mark)
    expect(Open3).to receive(:capture3).once.and_call_original
    Spec::Path::Guard.shell_check(first, home)
    shape_rc(other, second, mark)
    expect { Spec::Path::Guard.shell_check(second, other) }.not_to raise_error
  end

  it 'looks up again for a different zshrc shape' do
    first = false_bin(Spec::Path::Guard::NAMES)
    shape_rc(home, first, rand.to_s)
    Spec::Path::Guard.shell_check(first, home)
    shape_rc(home, first, rand.to_s)
    expect(Open3).to receive(:capture3).once.and_call_original
    Spec::Path::Guard.shell_check(first, home)
  end

  it 'refuses a zshrc that puts a real folder first' do
    bin = false_bin(Spec::Path::Guard::NAMES)
    real = false_bin(Spec::Path::Guard::NAMES)
    shape_rc(home, bin, rand.to_s)
    Spec::Path::Guard.shell_check(bin, home)
    zshrc("#{real}:#{bin}:/usr/bin:/bin")
    expect_abort(/zsh runs open from/) do
      Spec::Path::Guard.shell_check(bin, home)
    end
  end

  it 'looks up again when the PATH given to zsh changes' do
    dir = false_bin(Spec::Path::Guard::NAMES)
    Spec::Path::Guard.check([dir], with_path(dir))
    other = false_bin(Spec::Path::Guard::NAMES - %w[open])
    expect_abort(/zsh runs open from/) do
      Spec::Path::Guard.check([dir], with_path(other))
    end
  end
end
