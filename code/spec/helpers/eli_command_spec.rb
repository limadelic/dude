require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/eli_command'

describe Dude::Helpers::EliCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[ls eli] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:blocks) { [['🦋 moth', [['moth.wasp', '  moth.wasp']]]] }
  let(:check) { Object.new }
  let(:roster) { { 'moth.wasp' => { 'dom' => 'moth', 'type' => 'solo' } } }
  let(:lines) do
    ['🦋 moth', '  moth.wasp', '    local/x has a date', '1 of 2 fail']
  end

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).blocks { blocks }
    stub(registry).roster { roster }
    stub(Dude::Silo::EliCheck).new(blocks, roster) { check }
    stub(check).lines { lines }
  end

  describe '#call' do
    context 'when a silo fails' do
      before { stub(check).failed? { true } }

      it 'prints the lines and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("#{lines.join("\n")}\n").to_stdout
      end
    end

    context 'when no silo fails' do
      let(:lines) { ['0 of 1 fail'] }

      before { stub(check).failed? { false } }

      it 'prints the count and exits 0' do
        expect { sut.call }.to output("0 of 1 fail\n").to_stdout
      end
    end

    context 'when color is a filter of eli' do
      let(:words) { %w[color eli] }
      let(:lines) { ['0 of 1 fail'] }

      before { stub(check).failed? { false } }

      it 'checks the colored silos' do
        expect { sut.call }.to output("0 of 1 fail\n").to_stdout
      end
    end

    context 'when the word is global' do
      let(:words) { %w[eli global] }
      let(:native) { Object.new }

      before do
        stub(Dude::Helpers::EliNative).new('global') { native }
        stub(native).call { 0 }
      end

      it 'runs the native check and exits with its code' do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(0)
        end
      end
    end

    context 'when a filter comes before the word global' do
      let(:words) { %w[ls eli global] }

      it 'shows the usage and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(/Usage: dude FILTERS/).to_stderr
      end
    end
  end
end
