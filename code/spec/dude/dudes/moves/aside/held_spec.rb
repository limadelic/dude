require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/aside/held'

module Dude
  module Dudes
    module Moves
      describe Aside::Held do
        let(:sut) { described_class.new(registry, [job]) }
        let(:registry) { Object.new }
        let(:job) { { 'name' => 'dude', 'sessionId' => id, 'state' => state } }
        let(:id) { 'x9' }
        let(:state) { 'running' }
        let(:row) { { 'id' => 'd1', 'home' => '/fig/dude' } }

        before do
          stub(registry).removed { ['dude'] }
          stub(registry).removed_rows { { 'dude' => row } }
        end

        describe '#held_names' do
          let(:held) { sut.held_names(words) }
          let(:words) { %w[dude] }

          it('gives a name of another live session') do
            expect(held).to eq(words)
          end

          context 'when the session is his own' do
            let(:id) { 'd1' }

            it('gives none') { expect(held).to eq([]) }
          end

          context 'when his own session is stopped' do
            let(:id) { 'd1' }
            let(:state) { 'stopped' }

            it('gives none') { expect(held).to eq([]) }
          end

          context 'when the session is stopped' do
            let(:state) { 'stopped' }

            it('gives none') { expect(held).to eq([]) }
          end

          context 'when the words do not name him' do
            let(:words) { %w[dude.code] }

            it('gives none') { expect(held).to eq([]) }
          end

          context 'when the live job has another name' do
            before { job['name'] = 'fig' }

            it('gives none') { expect(held).to eq([]) }
          end

          context 'when the word is not a removed name' do
            let(:words) { %w[fig] }

            before { job['name'] = 'fig' }

            it('gives none') { expect(held).to eq([]) }
          end
        end

        describe '#taken?' do
          let(:taken) { sut.taken?('dude', path) }
          let(:path) { '/fig/dude' }
          let(:there) { true }

          before { stub(Files).exist?(path) { there } }

          it('is taken by another live session') { expect(taken).to be(true) }

          context 'when his own job works' do
            let(:id) { 'd1' }

            it('is free') { expect(taken).to be(false) }

            context 'when another folder has the name' do
              let(:path) { '/plum/dude' }

              it('is taken') { expect(taken).to be(true) }
            end

            context 'when the folder of the name is not there' do
              let(:path) { '/plum/dude' }
              let(:there) { false }

              it('is free') { expect(taken).to be(false) }
            end
          end

          context 'when his own job is stopped' do
            let(:id) { 'd1' }
            let(:state) { 'stopped' }

            it('is free') { expect(taken).to be(false) }
          end
        end

        describe '#hidden?' do
          let(:own) { { 'name' => 'dude', 'sessionId' => 'd1' } }

          it('shows another live session') do
            expect(sut.hidden?(job)).to be(false)
          end

          it('hides the removed one') { expect(sut.hidden?(own)).to be(true) }

          context 'when only the removed session is live' do
            let(:id) { 'd1' }

            it('hides it') { expect(sut.hidden?(job)).to be(true) }
          end

          context 'when another session of the name is stopped' do
            let(:state) { 'stopped' }

            it('hides it') { expect(sut.hidden?(job)).to be(true) }
          end

          context 'when the name is not removed' do
            before { job.update('name' => 'fig', 'state' => 'stopped') }

            it('shows it') { expect(sut.hidden?(job)).to be(false) }
          end

          context 'when the removed row has no id' do
            let(:row) { {} }

            it('shows a live session') { expect(sut.hidden?(job)).to be(false) }

            context 'when the live row has no session' do
              let(:id) { nil }

              it('hides it') { expect(sut.hidden?(job)).to be(true) }
            end
          end
        end
      end
    end
  end
end
