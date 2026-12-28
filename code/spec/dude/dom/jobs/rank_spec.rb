require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/rank'

module Dude
  module Dom
    module Jobs
      describe Rank do
        let(:sut) { described_class }
        let(:don) { 'el' }
        let(:created) { '2026-11-01T00:00:00.000Z' }
        let(:earlier) { '2026-10-01T00:00:00.000Z' }
        let(:later) { '2026-11-02T00:00:00.000Z' }
        let(:ranked) do
          rows.sort_by { |name, at| sut.of(name, don, created_at: at) }
        end

        context 'with a don' do
          let(:rows) { [['el.k'], ['aa']] }

          it('puts the don prefix first') do
            expect(ranked).to eq([['el.k'], ['aa']])
          end
        end

        context 'with a name that starts with the don' do
          let(:rows) { [['elk'], ['dd']] }

          it('is not a prefix') { expect(ranked).to eq([['dd'], ['elk']]) }
        end

        context 'with a name that has the don after a dot' do
          let(:rows) { [['zz.el'], ['zz']] }

          it('ranks only the start') do
            expect(ranked).to eq([['zz'], ['zz.el']])
          end
        end

        context 'with a dot in the don' do
          let(:don) { 'a.b' }
          let(:rows) { [['a!b'], ['a.b.']] }

          it('reads the don as text') do
            expect(ranked).to eq([['a.b.'], ['a!b']])
          end
        end

        context 'with no don' do
          let(:don) { nil }
          let(:rows) { [['zz.b'], ['zz.a']] }

          it('sorts the rows by name') do
            expect(ranked).to eq([['zz.a'], ['zz.b']])
          end
        end

        context 'with capitals' do
          let(:rows) { [['zz'], ['zZ']] }

          it('puts capitals first') { expect(ranked).to eq([['zZ'], ['zz']]) }
        end

        context 'with a fork' do
          let(:rows) { [['x.z'], ['x ⑂ y'], ['x']] }
          let(:want) { [['x'], ['x ⑂ y'], ['x.z']] }

          it('sorts a fork after its parent') { expect(ranked).to eq(want) }
        end

        context 'with nameless rows' do
          let(:rows) { [[nil, later], ['zz', created], [nil, earlier]] }
          let(:want) { [['zz', created], [nil, earlier], [nil, later]] }

          it('puts them last by created_at') { expect(ranked).to eq(want) }
        end

        it('nameless has no created_at') do
          expect(sut.of(nil, don)).to eq([2, nil])
        end
      end
    end
  end
end
