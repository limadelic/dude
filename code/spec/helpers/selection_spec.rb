require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/selection'

describe Dude::Helpers::Selection do
  include RR::DSL

  let(:sut) { described_class.new(words, types) }
  let(:words) { %w[dom rec forks] }
  let(:types) { %w[fork core] }
  let(:silo_list) { Object.new }

  before do
    stub(Dude::Silo::List).new { silo_list }
  end

  describe '#call' do
    context 'when the type comes before the dom' do
      let(:words) { %w[forks dom rec] }

      it 'prints the dom and type rows' do
        stub(silo_list).call('fork', dom: 'rec') { "🎳 rec\n  rec ⑂ new" }

        expect { sut.call }.to output("🎳 rec\n  rec ⑂ new\n").to_stdout
      end
    end

    context 'when the dom comes before the type' do
      it 'prints the dom and type rows' do
        stub(silo_list).call('fork', dom: 'rec') { "🎳 rec\n  rec ⑂ new" }

        expect { sut.call }.to output("🎳 rec\n  rec ⑂ new\n").to_stdout
      end
    end

    context 'when a name word matches no row' do
      let(:words) { %w[zzz] }

      it 'prints 0 silos' do
        stub(silo_list).call(nil, names: ['zzz']) { '' }

        expect { sut.call }.to output("0 silos\n").to_stdout
      end
    end

    context 'when a name word matches a row' do
      let(:words) { %w[nag] }

      it 'prints the rows without a count' do
        stub(silo_list).call(nil, names: ['nag']) { 'silo ⑂ nag' }

        expect { sut.call }.to output("silo ⑂ nag\n").to_stdout
      end
    end

    context 'when the dom and type match no row' do
      it 'prints nothing' do
        stub(silo_list).call('fork', dom: 'rec') { '' }

        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when two different doms are given' do
      let(:words) { %w[dom rec dom sun] }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when two different doms and a name word are given' do
      let(:words) { %w[dom rec dom sun nag] }

      it 'prints 0 silos' do
        expect { sut.call }.to output("0 silos\n").to_stdout
      end
    end

    %w[on off wake].each do |verb|
      context "when the word #{verb} is given" do
        let(:words) { ['nag', verb] }

        it 'exits 1 with the usage' do
          expect do
            expect { sut.call }.to(
              raise_error(SystemExit) do |error|
                expect(error.status).to eq(1)
              end
            )
          end.to output(/\AUsage/).to_stderr
        end
      end
    end
  end
end
