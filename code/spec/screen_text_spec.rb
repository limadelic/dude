require 'fileutils'
require 'tmpdir'
require_relative '../features/support/screen_text'

RSpec.describe ScreenText do
  let(:home) { Dir.mktmpdir }
  let(:bin) { Dir.mktmpdir }
  let(:wrong) { Dir.mktmpdir }
  let(:marker) { File.join(home, 'started') }
  let(:sut) do
    Class.new do
      include ScreenText
      attr_accessor :home, :bin, :guide, :session_id

      def command_env = super.merge('ZDOTDIR' => @home)
      def tag_pomo_env = {}
    end.new.tap { |sut| sut.home = home; sut.bin = bin }
  end

  def stand_in(dir, *names)
    names.each do |name|
      path = File.join(dir, name)
      File.write(path, "#!/bin/sh\nexit 0\n")
      File.chmod(0o755, path)
    end
  end

  def first_in_path(*dirs)
    path = [*dirs, '/usr/bin', '/bin'].join(':')
    File.write(File.join(home, '.zshrc'), "export PATH=\"#{path}\"\n")
  end

  it 'raises and does not start when a wrong open comes first' do
    stand_in(wrong, 'open', 'xdg-open')
    first_in_path(wrong)
    expect { sut.capture('touch', marker) }.to raise_error(/zsh runs open from/)
    expect(File.exist?(marker)).to be false
  end

  it 'guards only the own folder of a scenario that is not guide' do
    expect(sut.openers).to eq([Spec::PathGuard.dir])
  end

  it 'checks only the openers of a scenario that is not guide' do
    expect(sut.guarded).to eq(Spec::OpenCheck::NAMES)
  end

  it 'guards the own folder and the made-up bin of a guide scenario' do
    sut.guide = true
    expect(sut.openers).to eq([Spec::PathGuard.dir, bin])
  end

  it 'raises for a wrong open in a guide scenario' do
    sut.guide = true
    stand_in(wrong, 'open')
    stand_in(bin, 'open', 'xdg-open', 'claude', 'security')
    first_in_path(wrong, bin)
    expect { sut.capture('touch', marker) }.to raise_error(/zsh runs open from/)
  end

  it 'raises for a wrong claude in a guide scenario' do
    sut.guide = true
    stand_in(wrong, 'claude')
    stand_in(bin, 'open', 'xdg-open', 'claude', 'security')
    first_in_path(wrong, bin)
    expect { sut.capture('touch', marker) }
      .to raise_error(/zsh runs claude from/)
  end

  it 'raises for a wrong security in a guide scenario' do
    sut.guide = true
    stand_in(wrong, 'security')
    stand_in(bin, 'open', 'xdg-open', 'claude', 'security')
    first_in_path(wrong, bin)
    expect { sut.capture('touch', marker) }
      .to raise_error(/zsh runs security from/)
  end
end
