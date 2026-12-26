require 'tmpdir'
require 'dude/guide/opener'

RSpec.describe 'the opener at process level' do
  let(:opts) { { out: File::NULL, err: File::NULL } }

  before do
    allow(Process).to receive(:spawn).and_return(1)
    allow(Process).to receive(:detach)
  end

  def host(os)
    stub_const('RbConfig::CONFIG', RbConfig::CONFIG.merge('host_os' => os))
  end

  it 'runs open on a Mac with the address as one argument' do
    host('darwin23')
    Dude::Guide::Opener.new.call('http://x/?t=1&b=2')
    expect(Process).to have_received(:spawn)
      .with('open', 'http://x/?t=1&b=2', **opts)
  end

  it 'runs xdg-open elsewhere' do
    host('linux-gnu')
    Dude::Guide::Opener.new.call('http://x/?t=2')
    expect(Process).to have_received(:spawn)
      .with('xdg-open', 'http://x/?t=2', **opts)
  end

  it 'stops nothing when the opener is missing' do
    allow(Process).to receive(:spawn).and_raise(Errno::ENOENT)
    expect(Dude::Guide::Opener.new('no-such').call('http://x')).to be_nil
  end
end

RSpec.describe Dude::Guide::Opener do
  let(:bin) { Dir.mktmpdir }
  let(:got) { File.join(bin, 'got') }
  let(:path) { ENV.fetch('PATH') }

  before do
    %w[open xdg-open].each do |name|
      file = File.join(bin, name)
      File.write(file, %(#!/bin/sh\nprintf '%s' "$1" > "$(dirname "$0")/got"\n))
      File.chmod(0o755, file)
    end
    ENV['PATH'] = "#{bin}:#{path}"
  end

  after { ENV['PATH'] = path }

  it 'runs open with the url on a Mac' do
    described_class.new('open').call('http://127.0.0.1:9/?token=t')&.join
    expect(File.read(got)).to eq 'http://127.0.0.1:9/?token=t'
  end

  it 'runs xdg-open with the url elsewhere' do
    described_class.new('xdg-open').call('http://127.0.0.1:9/?token=x')&.join
    expect(File.read(got)).to eq 'http://127.0.0.1:9/?token=x'
  end

  it 'prints nothing and stops nothing when the command is missing' do
    expect { described_class.new('no-such-opener').call('http://x') }
      .not_to output.to_stdout_from_any_process
  end

  it 'does not raise when the command fails' do
    file = File.join(bin, 'broken')
    File.write(file, "#!/bin/sh\nexit 3\n")
    File.chmod(0o755, file)
    expect { described_class.new('broken').call('http://x')&.join }
      .not_to raise_error
  end
end
