require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/named'
module Dude
  module Interface
    module Target
      describe Named do
        let(:registry) { Object.new }
        let(:parentage) { Object.new }
        let(:rows) { {} }
        let(:terms) { [] }

        before do
          stub(registry).known_rows { rows }
          stub(registry).parentage { parentage }
        end

        def term(kind, name = nil)
          Filters::Filter.new(kind, name, false)
        end

        def refusal = described_class.new(terms, registry).refuse

        def refuses(name) = raise_error(Refusal, "#{name} is a fork")

        context 'with a live fork named in full' do
          let(:terms) { [term('@', 'oak ⑂ live')] }

          before { stub(parentage).fork?('oak ⑂ live') { true } }

          it('refuses a live fork') do
            expect { refusal }.to refuses('oak ⑂ live')
          end
        end

        context 'with two forks named in full' do
          let(:terms) { [term('@', 'oak ⑂ live'), term('@', 'oak ⑂ gone')] }

          before do
            stub(parentage).fork?('oak ⑂ live') { true }
            stub(parentage).fork?('oak ⑂ gone') { true }
          end

          it('refuses the first') do
            expect { refusal }.to refuses('oak ⑂ live')
          end
        end

        context 'with a fork named by suffix' do
          let(:terms) { [term('fork', 'gone')] }
          let(:rows) { { 'oak ⑂ live' => {}, 'oak ⑂ gone' => {} } }

          before do
            stub(parentage).fork?('oak ⑂ gone') { true }
            stub(parentage).fork_named?('oak ⑂ live', 'gone') { false }
            stub(parentage).fork_named?('oak ⑂ gone', 'gone') { true }
          end

          it('refuses by suffix') do
            expect { refusal }.to refuses('oak ⑂ gone')
          end
        end

        context 'with oak removed beside its removed fork' do
          let(:terms) { [term('@', 'oak ⑂ gone')] }
          let(:rows) do
            {
              'oak' => { 'removed' => true },
              'oak ⑂ gone' => { 'removed' => true }
            }
          end

          before { stub(parentage).fork?('oak ⑂ gone') { true } }

          it('refuses the fork') { expect { refusal }.to refuses('oak ⑂ gone') }
        end

        context 'with a plain dude' do
          let(:terms) { [term('@', 'oak')] }

          before { stub(parentage).fork?('oak') { false } }

          it('does not refuse a plain dude') { expect(refusal).to eq nil }
        end

        context 'with a dom set' do
          let(:terms) { [term('dom', 'plum')] }
          let(:rows) { { 'oak' => {}, 'oak ⑂ gone' => {} } }

          it('does not refuse a dom filter') { expect(refusal).to eq nil }
        end

        context 'with a type set' do
          let(:terms) { [term('solos')] }
          let(:rows) { { 'oak' => {}, 'oak ⑂ live' => {} } }

          it('does not refuse a type filter') { expect(refusal).to eq nil }
        end

        context 'with a glob set' do
          let(:terms) { [term('oak*')] }
          let(:rows) { { 'oak' => {}, 'oak ⑂ live' => {} } }

          it('does not refuse a glob filter') { expect(refusal).to eq nil }
        end
      end
    end
  end
end
