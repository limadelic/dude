require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/name_check'

module Dude
  module Interface
    module Target
      describe NameCheck do
        NoDude = Dudes::NoDude

        let(:sut) { described_class.new(selectors, registry, known) }
        let(:selectors) { [selector] }
        let(:selector) { Object.new }
        let(:registry) { Object.new }
        let(:known) { Object.new }
        let(:store) { Object.new }
        let(:exact) { Object.new }
        let(:rows) { { 'heron' => { 'type' => 'solo' } } }
        let(:text) { 'unknown dom: nope' }

        before { stub(Dudes::Dom::Store).new { store } }

        def set_selector(object, doms: [], dons: [], checks: [], dudes: [])
          stub(object).doms { doms }
          stub(object).dons { dons }
          stub(object).checks { checks }
          stub(object).dudes { dudes }
        end

        describe '#call' do
          context 'when a dom is named' do
            before do
              set_selector(selector, doms: ['elm'])
              mock(store).verify!('elm')
            end

            it('checks the dom') { sut.call }
          end

          context 'when a don is named' do
            before do
              set_selector(selector, dons: ['oak'])
              mock(store).verify!('oak')
            end

            it('checks the don') { sut.call }
          end

          context 'when the dom and the dude are both unknown' do
            before do
              set_selector(selector, doms: ['nope'], dudes: ['nope'])
              stub(store).verify!('nope') { raise Refusal, text }
            end

            it 'checks the dom before the dude' do
              expect { sut.call }.to raise_error(Refusal, 'unknown dom: nope')
            end
          end

          context 'when the dude is unknown' do
            before do
              set_selector(selector, dudes: ['nope'])
              stub(known).names { ['rec.one'] }
              mock(NoDude).named('nope', registry) { StandardError.new(text) }
            end

            let(:text) { 'no dude named nope' }
            let(:refusal) { raise_error(StandardError, text) }

            it('names the dude') { expect { sut.call }.to refusal }
          end

          context 'when no dude is named' do
            before do
              set_selector(selector)
              dont_allow(known).names
            end

            it('does not read the known names') { sut.call }
          end

          context 'when an idol name in the chain is unknown' do
            let(:text) { 'no idol named gecko' }

            before do
              set_selector(selector, checks: [['idol', 'gecko']])
              stub(known).names { ['rec.one'] }
              stub(registry).known_rows { {} }
              stub(Exact).new { exact }
              stub(exact).verify!('idol', 'gecko') { raise Refusal, text }
            end

            it 'exits 1 naming the idol' do
              expect { sut.call }.to raise_error(Refusal, text)
            end
          end

          context 'when a solo is known only to the registry rows' do
            before do
              set_selector(selector, checks: [['solo', 'heron']])
              stub(known).names { ['rec.one'] }
              stub(registry).known_rows { rows }
              mock(Exact).new(rows, ['rec.one']) { exact }
              stub(exact).verify!
            end

            it('gives the known rows and names to Exact') { sut.call }
          end
        end
      end
    end
  end
end
