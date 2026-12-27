require_relative '../../spec_helper'
require 'dude/hooks'

describe Dude::Hooks do
  include RR::DSL

  let(:sut) { described_class.new(groups: groups, file: file, record: record) }
  let(:groups) { Object.new }
  let(:file) { Object.new }
  let(:record) { Object.new }
  let(:data) { { 'theme' => 'dark' } }
  let(:other) { { 'theme' => 'dark', 'hooks' => {} } }
  let(:usage) { 'Usage: dude hooks [on|off]' }
  let(:broken) { 'settings.json is not valid JSON' }

  before { stub(file).read { data } }

  def run(*words) = sut.run(words)

  it 'prints the usage for any other word' do
    expect { run('nope') }.to raise_error(SystemExit, usage)
  end

  it 'prints the usage with no word' do
    expect { run }.to raise_error(SystemExit, usage)
  end

  it 'prints the usage with two words' do
    expect { run('on', 'off') }.to raise_error(SystemExit, usage)
  end

  describe 'on' do
    before { stub(groups).place(data) { placed } }

    context 'with hooks to add' do
      let(:placed) { other }

      before do
        mock(file).write(other).ordered
        mock(record).add_hooks(data, other).ordered
      end

      it 'writes them, records them and says on' do
        expect { run('on') }.to output("hooks are on\n").to_stdout
      end

      context 'with the defaults' do
        let(:sut) { described_class.new }

        before do
          stub(Dude::Bin).path { '/x/dude' }
          stub(Dude::Local::Session).home { '/h' }
          stub(described_class::Groups).new('/x/dude') { groups }
          stub(Dude::Settings::SettingsFile).new('/h/settings.json') { file }
          stub(Dude::Settings::SettingsRecord).new.with_no_args { record }
        end

        it 'writes the settings of the home' do
          expect { run('on') }.to output("hooks are on\n").to_stdout
        end
      end
    end

    context 'with the hooks there' do
      let(:placed) { data }

      before do
        dont_allow(file).write
        dont_allow(record).add_hooks
      end

      it 'writes nothing and says on already' do
        expect { run('on') }.to output("hooks are on already\n").to_stdout
      end
    end

    context 'with a manual group of ours in the hooks' do
      let(:recap) { { 'type' => 'command', 'command' => 'dude recap' } }
      let(:manual) { { 'matcher' => 'manual', 'hooks' => [recap] } }
      let(:data) { { 'hooks' => { 'PreCompact' => [manual] } } }
      let(:placed) { data }

      before do
        dont_allow(file).write
        dont_allow(record).add_hooks
      end

      it 'changes no byte and says on already' do
        expect { run('on') }.to output("hooks are on already\n").to_stdout
      end
    end

    context 'with an old minion line of an older gem' do
      let(:cmd) { { 'type' => 'command', 'command' => 'dude minion dude' } }
      let(:old) { { 'matcher' => 'Bash|Edit|Write', 'hooks' => [cmd] } }
      let(:data) do
        { 'theme' => 'dark', 'hooks' => { 'PreToolUse' => [old] } }
      end
      let(:placed) do
        {
          'theme' => 'dark',
          'hooks' => {
            'PreToolUse' => [
              {
                'hooks' => [
                  { 'type' => 'command', 'command' => '/x/dude minion' }
                ]
              }
            ],
            'PreCompact' => [
              {
                'hooks' => [
                  { 'type' => 'command', 'command' => '/x/dude recap' }
                ]
              }
            ],
            'SessionStart' => [
              {
                'matcher' => 'compact',
                'hooks' => [
                  { 'type' => 'command', 'command' => '/x/dude recap' }
                ]
              }
            ]
          }
        }
      end
      let(:said) { output("hooks are on\n").to_stdout }

      before do
        mock(file).write(placed).ordered
        mock(record).add_hooks(data, placed).ordered
      end

      it('writes the placed and says on') { expect { run('on') }.to said }
    end
  end

  describe 'off' do
    before { stub(groups).clear(data) { left } }

    context 'with hooks to take out' do
      let(:left) { other }

      before do
        mock(file).write(other).ordered
        mock(record).forget_hooks.ordered
      end

      it 'writes the rest, forgets the record and says off' do
        expect { run('off') }.to output("hooks are off\n").to_stdout
      end
    end

    context 'with no hooks' do
      let(:left) { data }

      before { mock(record).forget_hooks }

      it 'writes nothing, forgets the record and says off already' do
        expect { run('off') }.to output("hooks are off already\n").to_stdout
      end

      context 'with empty settings' do
        let(:data) { {} }

        before { dont_allow(file).write }

        it 'makes no file and says off already' do
          expect { run('off') }.to output("hooks are off already\n").to_stdout
        end
      end

      context 'with an empty hooks map' do
        let(:data) { { 'hooks' => {} } }

        before { dont_allow(file).write }

        it 'changes no byte and says off already' do
          expect { run('off') }.to output("hooks are off already\n").to_stdout
        end
      end
    end
  end

  describe '#on?' do
    before do
      stub(groups).place(data) { placed }
      dont_allow(file).write
    end

    context 'with the hooks there' do
      let(:placed) { data }

      it('is true') { expect(sut.on?).to be(true) }
    end

    context 'with hooks to add' do
      let(:placed) { other }

      it('is false') { expect(sut.on?).to be(false) }

      context 'with empty settings' do
        let(:data) { {} }

        it('is false and makes no file') { expect(sut.on?).to be(false) }
      end
    end
  end

  context 'with settings that are not valid JSON' do
    let(:data) { nil }

    before do
      dont_allow(file).write
      dont_allow(record).add_hooks
    end

    it 'stops on' do
      expect { run('on') }.to raise_error(SystemExit, broken)
    end

    it 'stops off' do
      expect { run('off') }.to raise_error(SystemExit, broken)
    end

    it 'stops on?' do
      expect { sut.on? }.to raise_error(SystemExit, broken)
    end
  end
end
