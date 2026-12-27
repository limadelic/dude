require 'fileutils'
require 'tmpdir'
require_relative '../features/support/run/screen_text'

RSpec.describe ScreenText do
  let(:home) { Dir.mktmpdir }
  let(:bin) { Dir.mktmpdir }
  let(:wrong) { Dir.mktmpdir }
  let(:marker) { File.join(home, 'started') }
  let(:sut) do
    Class.new do
      include ScreenText
      attr_accessor :home, :bin, :session_id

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

  it 'guards only the own folder' do
    expect(sut.openers).to eq([Spec::Path::Guard.dir])
  end

  it 'checks only the openers' do
    expect(sut.guarded).to eq(Spec::OpenCheck::NAMES)
  end
end
