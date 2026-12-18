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

    it 'exits with code 1 on failure' do
      stub(tcr_instance).run { false }

      expect { sut.invoke(:tcr, %w[file.rb]) }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      )
    end

    it 'passes files to Tcr' do
      files = %w[lib/foo.rb]
      mock(Dude::Dudes::Tcr).new(files) { tcr_instance }

      expect { sut.invoke(:tcr, files) }.to raise_error(SystemExit)
    end
  end

  describe '#reply' do
    before do
      stub(Dude::Dudes::Dudes).new { dudes }
      stub(dudes).current { dude }
    end

    it 'calls reply on current dude with to and msg' do
      mock(dude).reply(to: 'sender', msg: 'hello back')

      sut.invoke(:reply, ['sender', 'hello back'])
    end

    it 'raises error when no dude is running' do
      stub(dudes).current { nil }

      expect { sut.invoke(:reply, ['sender', 'hello']) }.to raise_error(
        'No dude running'
      )
    end
  end

  describe '#pub' do
    before do
      stub(Dude::Dudes::Pub).new { pub_instance }
      stub(Dir).pwd { '/proj' }
      stub(pub_instance).pub { 'myicon' }
    end

    it 'calls Pub.new with current working directory' do
      mock(Dude::Dudes::Pub).new(target: '/proj') { pub_instance }

      sut.invoke(:pub, ['myicon'])
    end

    it 'calls pub method with name argument' do
      mock(pub_instance).pub('/proj', 'myicon') { 'myicon' }

      sut.invoke(:pub, ['myicon'])
    end

    it 'prints the returned name' do
      expect { sut.invoke(:pub, ['myicon']) }.to output("myicon\n").to_stdout
    end

    it 'uses nil as default name when not provided' do
      mock(pub_instance).pub('/proj', nil) { '/proj' }

      sut.invoke(:pub, [])
    end
  end

  describe '#silo' do
    let(:silo_command) { Object.new }

    before { stub(Dude::Helpers::SiloCommand).new { silo_command } }

    it 'runs the silo check with the words given' do
      mock(silo_command).run(['rec ⑂ agg']) { nil }

      sut.invoke(:silo, ['rec ⑂ agg'])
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
  end

  describe 'silos' do
    let(:silo_list) { Object.new }

    before do
      stub(Dude::Silo::List).new { silo_list }
      stub(silo_list).call { 'alpha' }
    end

    it 'prints the silo list' do
      expect { Dude::Helpers::SilosCommand.new.list }
        .to output("alpha\n").to_stdout
    end
  end

  describe 'type commands' do
    let(:thor) { Class.new(Thor) }
    let(:silo_list) { Object.new }

    before do
      stub(Dude::Silo::List).new { silo_list }
    end

    it 'defines a plural command for each type' do
      Dude::Helpers::TypeCommands.new(%w[fork core]).define_on(thor)
      expect(thor.commands.keys).to include('forks', 'cores')
    end

    it 'prints the list of its type' do
      stub(silo_list).call('zeta') { 'beta' }
      Dude::Helpers::TypeCommands.new(%w[zeta]).define_on(thor)
      expect { thor.new.zetas }.to output("beta\n").to_stdout
    end

    context 'when the plural is already a command' do
      before do
        thor.desc 'cores', 'hand written'
        thor.define_method('cores') { puts 'hand' }
      end

      it 'keeps the existing command' do
        Dude::Helpers::TypeCommands.new(%w[core]).define_on(thor)
        expect(thor.commands['cores'].description).to eq('hand written')
      end
    end
  end

  describe 'commands' do
    it 'has no compact command' do
      expect(described_class.commands.keys).not_to include('compact')
    end
  end
end
