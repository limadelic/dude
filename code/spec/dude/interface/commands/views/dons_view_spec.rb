require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/views/dons_view'

module Dude
  module Interface
    module Commands
      module Views
        describe DonsView do
          let(:sut) { described_class.new(words, registry) }
          let(:words) { %w[dons] }
          let(:registry) { Object.new }
          let(:dude_list) { Object.new }

          before do
            stub(Dudes::Lists::List).new { dude_list }
            stub(dude_list).dons(minus: []) { 'plum' }
          end

          def run
            sut.call
          rescue SystemExit
            nil
          end

          def exit_one = having_attributes(status: 1)

          describe '#call' do
            context 'when no word is given' do
              before { mock(Terminal).puts('plum') }

              it('prints the dons') { sut.call }
            end

            context 'when a bare minus fork is given' do
              let(:words) { %w[dons -fork] }

              before do
                stub(dude_list).dons(minus: [{ forks: true }]) { 'alpha' }
                mock(Terminal).puts('alpha')
              end

              it('prints the dons without the fork rows') { sut.call }
            end

            context 'when a word is no minus fork' do
              let(:words) { %w[dons -nags] }

              before { mock(Terminal).warn(Helpers::Usage::TEXT) }

              it('prints the usage to stderr') { run }

              it('exits 1') { expect { sut.call }.to raise_error(exit_one) }
            end
          end
        end
      end
    end
  end
end
