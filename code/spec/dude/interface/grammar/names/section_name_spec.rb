require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/grammar/names/section_name'

module Dude
  module Interface
    module Grammar
      describe Names::SectionName do
        let(:sut) { described_class.new(words, registry) }
        let(:registry) { Object.new }
        let(:roster) { { 'lark ⑂ local' => {}, 'lark ⑂ trill' => {} } }

        before do
          stub(registry).roster { roster }
          stub(registry).doms { {} }
        end

        describe '#call' do
          context 'when a command word is the short name of a fork' do
            let(:words) { %w[local todo] }

            it 'does not read the word as that fork' do
              expect(sut.call).to be_nil
            end
          end

          context 'when the words are two short names' do
            let(:words) { %w[trill local todo] }

            it 'reads no fork' do
              expect(sut.call).to be_nil
            end
          end

          context 'when a short name is the name of a dom' do
            let(:words) { %w[trill todo] }

            before { stub(registry).doms { { 'trill' => {} } } }

            it 'does not read the word as that fork' do
              expect(sut.call).to be_nil
            end
          end

          context 'when a short name is not a command word' do
            let(:words) { %w[trill todo] }

            it 'reads the word as that fork' do
              expect(sut.call).to eq ['@', 'lark', '⑂', 'trill', 'todo']
            end
          end

          context 'when the words are the two words of a fork' do
            let(:words) { %w[lark trill todo] }

            it('reads the fork') do
              expect(sut.call).to eq(%w[@ lark ⑂ trill todo])
            end
          end

          context 'when a plan has an id before the short name' do
            let(:words) { %w[plan robin lark trill] }
            let(:fork) { %w[@ lark ⑂ trill plan robin] }

            it('reads the id after the fork') { expect(sut.call).to eq(fork) }
          end

          context 'when two forks end in the short name' do
            let(:words) { %w[trill todo] }
            let(:roster) { { 'lark ⑂ trill' => {}, 'fox ⑂ trill' => {} } }

            it('refuses it') { expect { sut.call }.to raise_error(Refusal) }
          end

          context 'when a session id is set' do
            let(:words) { %w[todo] }

            before { stub(Env).session { 'sid' } }

            it('names no default dude') { expect(sut.call).to be_nil }
          end

          context 'when no session id is set' do
            let(:words) { %w[todo] }
            let(:dude) { 'dude' }

            before { stub(Env).session { nil } }

            it('names the default') do
              expect(sut.call).to eq(['@', dude, 'todo'])
            end

            context 'when no dude is listed' do
              let(:roster) { {} }

              it('names no dude') { expect(sut.call).to be_nil }

              context 'with plan' do
                let(:words) { %w[plan hall] }

                it('names the default') do
                  expect(sut.call).to eq(%w[@ dude plan hall])
                end
              end
            end
          end
        end
      end
    end
  end
end
