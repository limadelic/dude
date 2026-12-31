require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/grammar/on_off_dude'

module Dude
  module Interface
    module Grammar
      describe OnOffDude do
        let(:registry) { Object.new }
        let(:at) { Object.new }
        let(:on_off) { described_class.new(registry, switches, at) }
        let(:taken) { on_off.taken?(group, word, rest) }
        let(:group) { %w[eli] }
        let(:word) { '-rm' }
        let(:rest) { [] }
        let(:roster) { {} }
        let(:removed) { [] }
        let(:trashed) { [] }
        let(:switches) { [] }
        let(:marked) { false }
        let(:plain) { false }

        before do
          stub(registry).roster { roster }
          stub(registry).restorable { removed + trashed }
          stub(at).marked?(group) { marked }
          stub(at).plain?(group) { plain }
        end

        context 'when the removed dude eli is the name' do
          let(:removed) { %w[eli] }
          let(:plain) { true }

          it('does not take a removed eli as the lint') do
            expect(taken).to be(false)
          end
        end

        context 'when the removed dude eli is in the scratch folder' do
          let(:trashed) { %w[eli] }
          let(:plain) { true }

          it('does not take a trashed eli') { expect(taken).to be(false) }
        end

        context 'when the command eli is no dude' do
          let(:plain) { true }
          let(:word) { 'on' }

          it('takes the command as plain') { expect(taken).to be(true) }
        end

        context 'when the group is marked' do
          let(:marked) { true }
          let(:group) { %w[kiwi] }
          let(:roster) { { 'kiwi' => {} } }
          let(:switches) { %w[kiwi] }
          let(:word) { 'on' }

          it('is not taken') { expect(taken).to be(false) }
        end

        context 'when the dude kiwi is in the roster and switched on' do
          let(:group) { %w[kiwi] }
          let(:roster) { { 'kiwi' => {} } }
          let(:switches) { %w[kiwi] }
          let(:word) { 'on' }

          it('is taken') { expect(taken).to be(true) }
        end

        context 'when the dude kiwi is in the roster and switched off' do
          let(:group) { %w[kiwi] }
          let(:roster) { { 'kiwi' => {} } }
          let(:switches) { %w[kiwi] }
          let(:word) { 'off' }

          it('is taken') { expect(taken).to be(true) }
        end

        context 'when the dude heron with a fork name is switched on' do
          let(:group) { %w[heron ⑂ pear] }
          let(:roster) { { 'heron ⑂ pear' => {} } }
          let(:switches) { ['heron ⑂ pear'] }
          let(:word) { 'on' }

          it('is taken') { expect(taken).to be(true) }
        end

        context 'when the dude kiwi is in the roster and not switched' do
          let(:group) { %w[kiwi] }
          let(:roster) { { 'kiwi' => {} } }
          let(:word) { 'on' }

          it('is not taken') { expect(taken).to be(false) }
        end

        context 'when kiwi is switched with a word that is no switch' do
          let(:group) { %w[kiwi] }
          let(:roster) { { 'kiwi' => {} } }
          let(:switches) { %w[kiwi] }
          let(:word) { 'rm' }

          it('is not taken') { expect(taken).to be(false) }
        end

        context 'when the dude kiwi is switched with words after the switch' do
          let(:group) { %w[kiwi] }
          let(:roster) { { 'kiwi' => {} } }
          let(:switches) { %w[kiwi] }
          let(:word) { 'on' }
          let(:rest) { %w[x] }

          it('is not taken') { expect(taken).to be(false) }
        end
      end
    end
  end
end
