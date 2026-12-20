require_relative '../spec_helper'
require 'thor'
require_relative '../../lib/dude/helpers/type_commands'

describe Dude::Helpers::TypeCommands do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
  let(:registry) { Object.new }
  let(:types) { %w[core idol] }
  let(:thor) { Class.new(Thor) }
  let(:silo_list) { Object.new }

  before do
    stub(Dude::Silo::List).new { silo_list }
    stub(registry).roster { types.to_h { |type| [type, { 'type' => type }] } }
  end

  it 'defines a plural command for each type' do
    sut.define_on(thor)

    expect(thor.commands.keys).to include('forks', 'cores')
  end

  it 'defines a singular command for each type and for fork' do
    sut.define_on(thor)

    expect(thor.commands.keys).to include('fork', 'core')
  end

  context 'when forks is the plural' do
    let(:types) { %w[core] }

    before do
      stub(silo_list).call(nil, forks: true) { 'oak ⑂ sprout' }
      sut.define_on(thor)
    end

    it 'prints the forks of every type' do
      expect { thor.new.forks }.to output("oak ⑂ sprout\n").to_stdout
    end
  end

  context 'when the singular is fork' do
    let(:types) { %w[core] }
    let(:name) { 'oak ⑂ sprout' }

    before do
      stub(silo_list).call(forks: true, silos: [name]) { 'oak ⑂ sprout' }
      sut.define_on(thor)
    end

    it 'lists the one fork by exact name' do
      expect { thor.new.fork(name) }.to output("oak ⑂ sprout\n").to_stdout
    end
  end

  context 'when forks follows a core name' do
    let(:types) { %w[core] }
    let(:exact) { Object.new }
    let(:agents) { Object.new }

    before do
      stub(Dude::Silo::Exact).new { exact }
      stub(exact).verify!('core', 'oak')
      stub(Dude::Loops::Agents).new { agents }
      stub(agents).rows('--all') { [] }
      stub(Dude::Dom::Store).new { Object.new }
      stub(silo_list).call('core', forks: true, named: 'oak') { 'oak ⑂ sprout' }
      sut.define_on(thor)
    end

    it 'lists the forks of that core' do
      expect { thor.new.core('oak', 'forks') }
        .to output("oak ⑂ sprout\n").to_stdout
    end
  end

  context 'when the type is core' do
    let(:types) { %w[core] }

    before do
      sut.define_on(thor)
    end

    context 'and no name is given' do
      before do
        stub(silo_list).call('core', forks: false) { 'beta' }
      end

      it 'prints the list of its type' do
        expect { thor.new.cores }.to output("beta\n").to_stdout
      end
    end

    context 'and a name is given' do
      let(:name) { 'alpha' }

      before do
        stub(silo_list).call('core', silos: [name]) { 'beta' }
      end

      it 'lists the one silo of its type by exact name' do
        expect { thor.new.core(name) }.to output("beta\n").to_stdout
      end
    end
  end

  context 'when the name is a verb word' do
    let(:types) { %w[core] }
    let(:name) { 'sort' }

    before do
      stub(silo_list).call('core', silos: [name]) { 'sorted' }
      sut.define_on(thor)
    end

    it 'treats the word as a name' do
      expect { thor.new.core(name) }.to output("sorted\n").to_stdout
    end
  end

  context 'when no name follows the singular command' do
    let(:types) { %w[core] }

    before do
      sut.define_on(thor)
    end

    it 'prints the usage and exits 1' do
      expect do
        expect { thor.new.core }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("Usage: dude core NAME\n").to_stderr
    end
  end

  context 'when no silo of the type has the name' do
    let(:types) { %w[core] }
    let(:name) { 'nobody' }

    before do
      stub(silo_list).call('core', silos: [name]) { '' }
      sut.define_on(thor)
    end

    it 'aborts with exit 1' do
      expect do
        expect { thor.new.core(name) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("no core named #{name}\n").to_stderr
    end
  end

  context 'when a reserved word follows the type' do
    let(:types) { %w[core] }
    let(:cores_usage) { 'cores [GLOB] [dom NAME] [silo NAME] [-FILTER]' }

    before do
      sut.define_on(thor)
    end

    it 'prints the usage and exits 1' do
      expect do
        expect { thor.start(%w[cores on]) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("Usage: dude #{cores_usage}\n").to_stderr
    end
  end

  context 'when the type is idol' do
    let(:types) { %w[idol] }
    let(:name) { 'kent' }
    let(:exact) { Object.new }

    before do
      stub(Dude::Silo::Exact).new { exact }
      stub(exact).verify!('idol', name)
      stub(silo_list).call('idol', named: name) { 'beta.kent' }
      sut.define_on(thor)
    end

    it 'lists the idols with the role' do
      expect { thor.new.idol(name) }.to output("beta.kent\n").to_stdout
    end
  end

  context 'when the type is idol and the name is unknown' do
    let(:types) { %w[idol] }
    let(:name) { 'gecko' }
    let(:exact) { Object.new }

    before do
      stub(Dude::Silo::Exact).new { exact }
      stub(exact).verify!('idol', name) { abort "no idol named #{name}" }
      sut.define_on(thor)
    end

    it 'aborts with exit 1' do
      expect do
        expect { thor.new.idol(name) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("no idol named #{name}\n").to_stderr
    end
  end

  context 'when the type is core and the name is a role' do
    let(:types) { %w[core] }
    let(:name) { 'kent' }

    before do
      stub(silo_list).call('core', silos: [name]) { '' }
      sut.define_on(thor)
    end

    it 'aborts with exit 1' do
      expect do
        expect { thor.new.core(name) }.to(
          raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        )
      end.to output("no core named #{name}\n").to_stderr
    end
  end

  context 'when forks follow the idol role' do
    let(:types) { %w[idol] }
    let(:selection) { Object.new }

    before do
      stub(Dude::Helpers::Selection).new(
        'forks', ['forks', 'idol', 'kent'], registry
      ) { selection }
      mock(selection).call { puts 'kent forks' }
      sut.define_on(thor)
    end

    it 'lists the forks of the idols with the role' do
      expect { thor.new.idol('kent', 'forks') }
        .to output("kent forks\n").to_stdout
    end
  end

  context 'when a type is named don' do
    let(:types) { %w[don] }

    before do
      thor.desc 'dons', 'explicit'
      thor.define_method('dons') { puts 'explicit' }
    end

    it 'keeps the explicit dons command' do
      sut.define_on(thor)

      expect(thor.commands['dons'].description).to eq('explicit')
    end
  end

  context 'when the plural is already a command' do
    let(:types) { %w[core] }

    before do
      thor.desc 'cores', 'hand written'
      thor.define_method('cores') { puts 'hand' }
    end

    it 'keeps the existing command' do
      sut.define_on(thor)

      expect(thor.commands['cores'].description).to eq('hand written')
    end
  end
end
