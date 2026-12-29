require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/timeout_command'

module Dude
  module Helpers
    module Acts
      describe TimeoutCommand do
        let(:sut) { described_class.new(words, registry, record) }
        let(:run) { sut.call }
        let(:registry) { Object.new }
        let(:record) { Object.new }
        let(:store) { Object.new }
        let(:parentage) { Object.new }
        let(:timeout) { nil }
        let(:line) { '5 default' }
        let(:no_dude) { 'no dude named gecko' }
        let(:no_dom) { 'unknown dom: gecko' }

        def status
          run
        rescue SystemExit
          nil
        end

        before do
          stub(registry).known { %w[otter crow] }
          stub(registry).parentage { parentage }
          stub(parentage).dom('otter') { 'fig' }
          stub(record).timeout { timeout }
        end

        describe 'with no name and no number' do
          let(:words) { %w[timeout] }

          before do
            dont_allow(record).set_timeout(anything)
            mock(Terminal).puts(line)
          end

          it('prints the default') { run }

          context 'with a default set' do
            let(:timeout) { { 'default' => 7 } }
            let(:line) { '7 default' }

            it('prints the set default') { run }
          end
        end

        describe 'with a number and no name' do
          let(:words) { %w[timeout 7] }
          let(:line) { '7 default' }

          before do
            mock(record).set_timeout({ 'default' => 7 })
            mock(Terminal).puts(line)
          end

          it('sets the default') { run }
        end

        describe 'with a dom' do
          let(:words) { %w[dom fig timeout] }
          let(:timeout) { { 'doms' => { 'fig' => 10 } } }
          let(:line) { '10 dom fig' }

          before do
            stub(Dom::Store).new(registry) { store }
            stub(store).verify!('fig')
            dont_allow(record).set_timeout(anything)
            mock(Terminal).puts(line)
          end

          it('prints the dom time') { run }
        end

        describe 'with a number and a dom' do
          let(:words) { %w[dom fig timeout 10] }
          let(:line) { '10 dom fig' }

          before do
            stub(Dom::Store).new(registry) { store }
            stub(store).verify!('fig')
            mock(record).set_timeout({ 'doms' => { 'fig' => 10 } })
            mock(Terminal).puts(line)
          end

          it('sets the time of the dom') { run }
        end

        describe 'with a dude' do
          let(:words) { %w[@ otter timeout] }
          let(:timeout) { { 'dudes' => { 'otter' => 3 } } }
          let(:line) { '3 otter' }

          before do
            stub(registry).load
            dont_allow(record).set_timeout(anything)
            mock(Terminal).puts(line)
          end

          it('prints the dude time') { run }
        end

        describe 'with a number and a dude' do
          let(:words) { %w[@ otter timeout 3] }
          let(:line) { '3 otter' }

          before do
            stub(registry).load
            mock(record).set_timeout({ 'dudes' => { 'otter' => 3 } })
            mock(Terminal).puts(line)
          end

          it('sets the time of the dude') { run }
        end

        describe 'with a dude of no dom' do
          let(:words) { %w[@ crow timeout] }

          before do
            stub(registry).load
            stub(parentage).dom('crow') { nil }
            dont_allow(record).set_timeout(anything)
            mock(Terminal).puts(line)
          end

          it('prints the default') { run }
        end

        describe 'with a dude that has no time of its own' do
          let(:words) { %w[@ otter timeout] }
          let(:timeout) { { 'doms' => { 'fig' => 10 } } }
          let(:line) { '10 dom fig' }

          before do
            stub(registry).load
            dont_allow(record).set_timeout(anything)
            mock(Terminal).puts(line)
          end

          it('takes the dom time') { run }
        end

        describe 'with a number and a dude that has other times' do
          let(:words) { %w[@ otter timeout 3] }
          let(:timeout) { { 'dudes' => { 'crow' => 4 } } }
          let(:kept) { { 'dudes' => { 'crow' => 4, 'otter' => 3 } } }
          let(:line) { '3 otter' }

          before do
            stub(registry).load
            mock(record).set_timeout(kept)
            mock(Terminal).puts(line)
          end

          it('keeps the other times') { run }
        end

        describe 'with a dude and the roster' do
          let(:words) { %w[@ otter timeout] }

          before do
            mock(registry).load
            mock(Terminal).puts(line)
          end

          it('loads the roster') { run }
        end

        describe 'with two names' do
          let(:words) { %w[@ otter @ crow timeout] }

          before do
            dont_allow(record).set_timeout(anything)
            mock(Terminal).warn(Usage::TEXT)
            mock(Terminal).exit(1) { raise SystemExit }
          end

          it('is the usage') { status }
        end

        describe 'with a dude that is not named' do
          let(:words) { %w[@ gecko timeout 5] }

          before do
            stub(registry).load
            dont_allow(record).set_timeout(anything)
          end

          it('is refused') do
            expect { run }.to raise_error(SystemExit, no_dude)
          end
        end

        describe 'with a dom that is not named' do
          let(:words) { %w[dom gecko timeout 5] }

          before do
            stub(Dom::Store).new(registry) { store }
            stub(store).verify!('gecko') { raise Refusal, 'unknown dom: gecko' }
            dont_allow(record).set_timeout(anything)
          end

          it('is refused') { expect { run }.to raise_error(SystemExit, no_dom) }
        end

        describe 'with a list filter' do
          let(:words) { %w[ls timeout 5] }

          before do
            dont_allow(record).set_timeout(anything)
            mock(Terminal).warn(Usage::TEXT)
            mock(Terminal).exit(1) { raise SystemExit }
          end

          it('is the usage') { status }
        end
      end
    end
  end
end
