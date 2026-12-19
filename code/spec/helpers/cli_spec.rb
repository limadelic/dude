require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'
require_relative '../../lib/dude/dudes/tcr'

describe Dude::Helpers::Cli do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:tcr_instance) { Object.new }
  let(:dude) { Object.new }
  let(:dudes) { Object.new }
  let(:pub_instance) { Object.new }

  describe '#tcr' do
    before do
      stub(Dude::Dudes::Tcr).new { tcr_instance }
      stub(tcr_instance).run { true }
    end

    it 'exits with code 0 on success' do
      expect { sut.invoke(:tcr, %w[file.rb]) }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(0)
        end
      )
    end

    context 'when the run fails' do
      before { stub(tcr_instance).run { false } }

      it 'exits with code 1 on failure' do
        expect { sut.invoke(:tcr, %w[file.rb]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end
    end

    context 'when given files' do
      let(:files) { %w[lib/foo.rb] }

      before { mock(Dude::Dudes::Tcr).new(files) { tcr_instance } }

      it 'passes files to Tcr' do
        expect { sut.invoke(:tcr, files) }.to raise_error(SystemExit)
      end
    end
  end

  describe '#reply' do
    before do
      stub(Dude::Dudes::Dudes).new { dudes }
      stub(dudes).current { dude }
    end

    context 'when a dude is running' do
      before { mock(dude).reply(to: 'sender', msg: 'hello back') }

      it 'calls reply on current dude with to and msg' do
        sut.invoke(:reply, ['sender', 'hello back'])
      end
    end

    context 'when no dude is running' do
      before { stub(dudes).current { nil } }

      it 'raises error when no dude is running' do
        expect { sut.invoke(:reply, ['sender', 'hello']) }.to raise_error(
          'No dude running'
        )
      end
    end
  end

  describe '#pub' do
    before do
      stub(Dude::Dudes::Pub).new { pub_instance }
      stub(Dir).pwd { '/proj' }
      stub(pub_instance).pub { 'myicon' }
    end

    context 'when Pub is created for the working directory' do
      before { mock(Dude::Dudes::Pub).new(target: '/proj') { pub_instance } }

      it 'calls Pub.new with current working directory' do
        sut.invoke(:pub, ['myicon'])
      end
    end

    context 'when a name is given' do
      before { mock(pub_instance).pub('/proj', 'myicon') { 'myicon' } }

      it 'calls pub method with name argument' do
        sut.invoke(:pub, ['myicon'])
      end
    end

    it 'prints the returned name' do
      expect { sut.invoke(:pub, ['myicon']) }.to output("myicon\n").to_stdout
    end

    context 'when no name is given' do
      before { mock(pub_instance).pub('/proj', nil) { '/proj' } }

      it 'uses nil as default name' do
        sut.invoke(:pub, [])
      end
    end
  end

  describe '#silo' do
    let(:silo_command) { Object.new }

    before { stub(Dude::Helpers::SiloCommand).new { silo_command } }

    context 'when a silo is named' do
      before { mock(silo_command).run(['rec ⑂ agg']) { nil } }

      it 'runs the silo check with the words given' do
        sut.invoke(:silo, ['rec ⑂ agg'])
      end
    end
  end

  describe '#dom' do
    let(:store) { Object.new }
    let(:registry) { Object.new }
    let(:silo_list) { Object.new }
    let(:dom_usage) do
      'dom NAME [sort] [silo NAME] [<type>s [GLOB]] [nags|loops] [-FILTER]'
    end

    before do
      stub(Dude::Helpers).registry { registry }
      stub(Dude::Silo::List).new { silo_list }
      stub(registry).doms { {} }
      stub(registry).roster { { 'alpha.solo' => { 'type' => 'solo' } } }
      stub(store).verify!
      stub(store).verify!('nosuch') { abort 'unknown dom: nosuch' }
      stub(Dude::Dom::Store).new { store }
    end

    it 'prints the usage for an action it does not know' do
      expect do
        expect { sut.invoke(:dom, %w[sancho on]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("Usage: dude #{dom_usage}\n").to_stderr
    end

    context 'when the action is sort' do
      let(:sort) { Object.new }

      before do
        stub(Dude::Dom::Sort).new('sancho') { sort }
        mock(sort).call
      end

      it 'runs the sort' do
        expect { sut.invoke(:dom, %w[sancho sort]) }.not_to raise_error
      end
    end

    context 'when the action is fork' do
      before do
        dont_allow(Dude::Dom::Fork).new
        dont_allow(File).write
      end

      it 'prints the usage for fork with a name' do
        expect do
          expect { sut.invoke(:dom, %w[sancho fork wren]) }.to(
            raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          )
        end.to output("Usage: dude #{dom_usage}\n").to_stderr
      end

      it 'prints the usage for fork alone' do
        expect do
          expect { sut.invoke(:dom, %w[sancho fork]) }.to(
            raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          )
        end.to output("Usage: dude #{dom_usage}\n").to_stderr
      end

      it 'prints the usage for a fork name of more words' do
        expect do
          expect { sut.invoke(:dom, %w[sancho fork wren dew]) }.to(
            raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          )
        end.to output("Usage: dude #{dom_usage}\n").to_stderr
      end
    end

    context 'when the dom is known' do
      before { mock(silo_list).call(nil, forks: false, dom: 'sancho') { '' } }

      it 'lists the silos of a known dom' do
        sut.invoke(:dom, %w[sancho])
      end
    end

    context 'when the type is given' do
      before do
        mock(silo_list).call('solo', forks: false, dom: 'sancho') { '' }
      end

      it 'lists the silos of a dom filtered to the type' do
        sut.invoke(:dom, %w[sancho solos])
      end
    end

    it 'exits with an error for a dom that is not known' do
      expect do
        expect { sut.invoke(:dom, %w[nosuch]) }.to raise_error(SystemExit)
      end.to output("unknown dom: nosuch\n").to_stderr
    end

    context 'when the dom has no rows left' do
      before { stub(silo_list).call { '' } }

      it 'prints nothing' do
        expect { sut.invoke(:dom, %w[sancho]) }.to output('').to_stdout
      end
    end

    context 'when a glob matches no row' do
      before do
        mock(silo_list)
          .call(nil, forks: false, dom: 'sancho', globs: ['bogus*']) { '' }
      end

      it 'prints nothing' do
        expect do
          sut.invoke(:dom, %w[sancho silos bogus*])
        end.to output('').to_stdout
      end
    end
  end

  describe '#doms' do
    let(:dom_list) { Object.new }

    before do
      stub(Dude::Dom::List).new { dom_list }
      stub(dom_list).call { 'alpha 2' }
    end

    it 'prints the dom list' do
      expect { sut.invoke(:doms) }.to output("alpha 2\n").to_stdout
    end

    it 'prints the same output for a bare dom' do
      expect { sut.invoke(:dom, []) }.to output("alpha 2\n").to_stdout
    end
  end

  describe 'Thor usage errors' do
    it 'exits 1 with no deprecation warning' do
      expect do
        expect { described_class.start(%w[doms extra]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output(/\AERROR[^\n]*\nUsage[^\n]*\n\z/).to_stderr
    end

    it 'prints the silos usage and exits 1 for a minus word first' do
      expect do
        expect { described_class.start(%w[-forks]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output(/\AUsage: dude silos /).to_stderr
    end
  end

  describe 'silos' do
    let(:registry) { Object.new }
    let(:silo_list) { Object.new }
    let(:silos_usage) do
      'silos [GLOB] [dom NAME] [silo NAME] [<type>s [GLOB]] ' \
        '[nags|loops] [-FILTER]'
    end

    before do
      stub(Dude::Helpers).registry { registry }
      stub(registry).doms { {} }
      stub(registry).roster { {} }
      stub(Dude::Silo::List).new { silo_list }
      stub(silo_list).call { 'alpha' }
    end

    it 'prints the silo list' do
      expect { Dude::Helpers::SilosCommand.new.list }
        .to output("alpha\n").to_stdout
    end

    it 'prints the usage for an action it does not know' do
      expect do
        expect { described_class.start(%w[silos on]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("Usage: dude #{silos_usage}\n").to_stderr
    end
  end

  describe 'silos with a glob' do
    let(:registry) { Object.new }
    let(:store) { Object.new }
    let(:agents) { Object.new }
    let(:jobs) { Object.new }
    let(:roster) do
      {
        'alpha.widget' => { 'type' => 'widget', 'dom' => 'zulu' },
        'beta.widget' => { 'type' => 'widget', 'dom' => 'zulu' },
        'gamma' => { 'type' => 'solo', 'dom' => 'zulu' }
      }
    end
    let(:live) do
      [
        { 'name' => 'alpha.widget', 'sessionId' => 'a1' },
        { 'name' => 'beta.widget', 'sessionId' => 'b2' },
        { 'name' => 'gamma', 'sessionId' => 'g3' }
      ]
    end

    before do
      stub(Dude::Helpers).registry { registry }
      stub(registry).doms { {} }
      stub(registry).roster { roster }
      stub(Dude::Dom::Store).new { store }
      stub(store).load { [{ 'name' => 'zulu' }] }
      stub(store).path_of { '/nowhere/zulu' }
      stub(Dude::Loops::Agents).new { agents }
      stub(agents).rows('--all') { live }
      stub(Dude::Job::Reader).new { jobs }
      stub(jobs).call { [] }
    end

    it 'prints only the rows that match the glob' do
      expect { described_class.start(%w[silos *widget]) }
        .to output("zulu\n  alpha.widget\n  beta.widget\n").to_stdout
    end
  end

  describe 'type commands from the roster' do
    it 'defines a plural command for each roster type' do
      expect(described_class.commands.keys)
        .to include('widgets', 'gizmos', 'solos')
    end
  end

  describe 'commands' do
    it 'has no compact command' do
      expect(described_class.commands.keys).not_to include('compact')
    end
  end
end
