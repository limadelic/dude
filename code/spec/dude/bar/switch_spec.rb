require_relative '../../spec_helper'
require 'dude/bar'

describe Dude::Bar::Switch do
  include RR::DSL

  let(:command) { '/opt/tools/dude bar' }
  let(:state) { Object.new }
  let(:file) { Object.new }
  let(:record) { Object.new }
  let(:sut) do
    described_class.new(state, command: command, file: file, record: record)
  end
  let(:ours) { { 'type' => 'command', 'command' => command, 'padding' => 0 } }
  let(:old) { ours.merge('command' => '/old/dude status_line') }
  let(:other) { ours.merge('command' => '/usr/bin/tool status_line') }
  let(:bare) { { 'theme' => 'dark', 'env' => { 'A' => '1' } } }
  let(:settings) { bare }

  before do
    stub(file).read { settings }
    dont_allow(state).set
    dont_allow(state).sort
    dont_allow(Dude::Bar::State).new
  end

  def halt
    yield
  rescue SystemExit => e
    e.message
  end

  describe '#on' do
    let(:turn) { halt { sut.on } }
    let(:already_on) { output("bar is on already\n").to_stdout }

    context 'with no status line' do
      before do
        mock(file).write(bare.merge('statusLine' => ours))
        mock(record).statusline(ours)
      end

      it('adds it') { expect { turn }.to output("bar is on\n").to_stdout }
    end

    context 'with our status line at another path' do
      let(:settings) { { 'statusLine' => old, 'theme' => 'dark' } }

      before do
        mock(file).write({ 'statusLine' => ours, 'theme' => 'dark' })
        mock(record).statusline(ours)
      end

      it('aims it') { expect { turn }.to output("bar is on\n").to_stdout }
    end

    context 'with our status line at this path' do
      let(:settings) { { 'statusLine' => ours } }

      before do
        dont_allow(file).write
        dont_allow(record).statusline
      end

      it('writes nothing') { expect { turn }.to already_on }
    end
  end

  describe '#off' do
    let(:turn) { halt { sut.off } }
    let(:said_off) { output("bar is off\n").to_stdout }
    let(:already_off) { output("bar is off already\n").to_stdout }

    context 'with a bar to forget' do
      before do
        mock(state).forget
        mock(record).forget_bar
      end

      context 'with our status line' do
        let(:settings) { { 'theme' => 'dark', 'statusLine' => ours, 'a' => 1 } }

        before { mock(file).write({ 'theme' => 'dark', 'a' => 1 }) }

        it('takes it out') { expect { turn }.to said_off }
      end

      context 'with our status line at another path' do
        let(:settings) { { 'statusLine' => old } }

        before { mock(file).write({}) }

        it('takes it out') { expect { turn }.to said_off }
      end

      context 'with no status line' do
        before { dont_allow(file).write }

        it('writes nothing') { expect { turn }.to already_off }
      end
    end
  end

  context 'with settings that it must not change' do
    before do
      dont_allow(file).write
      dont_allow(state).forget
      dont_allow(record).statusline
      dont_allow(record).forget_bar
    end

    context 'with another status line' do
      let(:settings) { { 'statusLine' => other } }
      let(:stop) do
        raise_error(SystemExit, 'failed: another status line is there')
      end

      it('does not go on') { expect { sut.on }.to stop }
      it('does not go off') { expect { sut.off }.to stop }
      it('is off') { expect(sut.word).to eq 'off' }
    end

    context 'with settings that are not valid' do
      let(:settings) { nil }
      let(:stop) do
        raise_error(SystemExit, 'failed: settings.json is not valid JSON')
      end

      it('does not go on') { expect { sut.on }.to stop }
      it('does not go off') { expect { sut.off }.to stop }
      it('has no word') { expect { sut.word }.to stop }
    end
  end

  describe '#word' do
    context 'with our status line' do
      let(:settings) { { 'statusLine' => old } }

      it('is on') { expect(sut.word).to eq 'on' }
    end

    context 'with no status line' do
      it('is off') { expect(sut.word).to eq 'off' }
    end
  end

  context 'with the default file' do
    let(:sut) { described_class.new(state, command: command, record: record) }

    before do
      mock(Dude::Local::Session).home { '/made/up/.claude' }
      mock(Dude::Settings::SettingsFile)
        .new('/made/up/.claude/settings.json') { file }
    end

    it('reads the settings of home') { expect(sut.word).to eq 'off' }
  end

  context 'with the default command' do
    let(:sut) { described_class.new(state, file: file, record: record) }
    let(:settings) { { 'statusLine' => ours } }
    let(:already) { output("bar is on already\n").to_stdout }

    before do
      mock(Dude::Bin).path { '/opt/tools/dude' }
      dont_allow(file).write
    end

    it('is on already') { expect { halt { sut.on } }.to already }
  end

  context 'with the default record' do
    let(:sut) { described_class.new(state, command: command, file: file) }
    let(:turn) { halt { sut.on } }

    before do
      mock(Dude::Settings::SettingsRecord).new { record }
      mock(file).write(bare.merge('statusLine' => ours))
      mock(record).statusline(ours)
    end

    it('adds it') { expect { turn }.to output("bar is on\n").to_stdout }
  end
end
