require_relative '../../../../spec_helper'
require 'dude/interface/commands/acts/timeout_command'
require 'dude/dudes/lists/known'

module Dude
  module Interface
    module Commands
      module Acts
        describe TimeoutCommand do
          let(:sut) { described_class.new(words, registry, saved) }
          let(:run) { sut.call }
          let(:registry) { Object.new }
          let(:saved) { Object.new }
          let(:store) { Object.new }
          let(:parentage) { Object.new }
          let(:known) { Object.new }
          let(:no_dude) { 'no dude named gecko' }
          let(:no_dom) { 'unknown dom: gecko' }

          def status
            run
          rescue SystemExit
            nil
          end

          before do
            stub(registry).known { %w[otter crow] }
            stub(Dudes::Lists::Known).new(registry) { known }
            stub(known).dude? { |name| %w[otter crow].include?(name) }
            stub(registry).parentage { parentage }
            stub(parentage).dom('otter') { 'fig' }
          end

          describe 'with no name and no number' do
            let(:words) { %w[timeout] }
            let(:shown) { [5, 'default'] }
            let(:line) { '5 default' }

            before do
              stub(saved).of(nil, nil) { shown }
              dont_allow(saved).change(anything, anything, anything)
              mock(Terminal).puts(line)
            end

            it('prints the default') { run }

            context 'with a default set' do
              let(:shown) { [7, 'default'] }
              let(:line) { '7 default' }

              it('prints the set default') { run }
            end
          end

          describe 'with a number and no name' do
            let(:words) { %w[timeout 7] }

            before do
              mock(saved).change(:default, nil, 7)
              stub(saved).of(nil, nil) { [7, 'default'] }
              mock(Terminal).puts('7 default')
            end

            it('sets the default') { run }
          end

          describe 'with a dom' do
            let(:words) { %w[dom fig timeout] }

            before do
              stub(Dudes::Dom::Store).new(registry) { store }
              stub(store).verify!('fig')
              stub(saved).of(nil, 'fig') { [10, 'dom fig'] }
              dont_allow(saved).change(anything, anything, anything)
              mock(Terminal).puts('10 dom fig')
            end

            it('prints the dom time') { run }
          end

          describe 'with a number and a dom' do
            let(:words) { %w[dom fig timeout 10] }

            before do
              stub(Dudes::Dom::Store).new(registry) { store }
              stub(store).verify!('fig')
              mock(saved).change(:dom, 'fig', 10)
              stub(saved).of(nil, 'fig') { [10, 'dom fig'] }
              mock(Terminal).puts('10 dom fig')
            end

            it('sets the time of the dom') { run }
          end

          describe 'with a dude' do
            let(:words) { %w[@ otter timeout] }

            before do
              stub(registry).load
              stub(saved).of('otter', 'fig') { [3, 'otter'] }
              dont_allow(saved).change(anything, anything, anything)
              mock(Terminal).puts('3 otter')
            end

            it('prints the dude time') { run }
          end

          describe 'with a number and a dude' do
            let(:words) { %w[@ otter timeout 3] }

            before do
              stub(registry).load
              mock(saved).change(:dude, 'otter', 3)
              stub(saved).of('otter', 'fig') { [3, 'otter'] }
              mock(Terminal).puts('3 otter')
            end

            it('sets the time of the dude') { run }
          end

          describe 'with a dude of no dom' do
            let(:words) { %w[@ crow timeout] }

            before do
              stub(registry).load
              stub(parentage).dom('crow') { nil }
              stub(saved).of('crow', nil) { [5, 'default'] }
              dont_allow(saved).change(anything, anything, anything)
              mock(Terminal).puts('5 default')
            end

            it('prints the default') { run }
          end

          describe 'with a dude that has no time of its own' do
            let(:words) { %w[@ otter timeout] }

            before do
              stub(registry).load
              stub(saved).of('otter', 'fig') { [10, 'dom fig'] }
              dont_allow(saved).change(anything, anything, anything)
              mock(Terminal).puts('10 dom fig')
            end

            it('takes the dom time') { run }
          end

          describe 'with a dude and the roster' do
            let(:words) { %w[@ otter timeout] }

            before do
              mock(registry).load
              stub(saved).of('otter', 'fig') { [5, 'default'] }
              mock(Terminal).puts('5 default')
            end

            it('loads the roster') { run }
          end

          describe 'with a dude switched off' do
            let(:words) { %w[@ otter timeout off] }

            before do
              stub(registry).load
              mock(saved).change(:dude, 'otter', nil)
              stub(saved).of('otter', 'fig') { [10, 'dom fig'] }
              mock(Terminal).puts('10 dom fig')
            end

            it('clears the time of the dude') { run }
          end

          describe 'with two names' do
            let(:words) { %w[@ otter @ crow timeout] }

            before do
              dont_allow(saved).change(anything, anything, anything)
              mock(Terminal).warn(Usage::TEXT)
              mock(Terminal).exit(1) { raise SystemExit }
            end

            it('is the usage') { status }
          end

          describe 'with a live dude that has no row' do
            let(:words) { %w[@ sage timeout] }

            before do
              stub(registry).load
              stub(known).dude? { |name| %w[otter crow sage].include?(name) }
              stub(parentage).dom('sage') { nil }
              stub(saved).of('sage', nil) { [5, 'default'] }
              mock(Terminal).puts('5 default')
            end

            it('has a time limit') { run }
          end

          describe 'with a dude that is not named' do
            let(:words) { %w[@ gecko timeout 5] }

            before do
              stub(registry).load
              dont_allow(saved).change(anything, anything, anything)
            end

            it('is refused') do
              expect { run }.to raise_error(SystemExit, no_dude)
            end
          end

          describe 'with a dom that is not named' do
            let(:words) { %w[dom gecko timeout 5] }
            let(:unnamed) { raise_error(SystemExit, no_dom) }

            before do
              stub(Dudes::Dom::Store).new(registry) { store }
              stub(store).verify!('gecko') {
                raise Refusal, 'unknown dom: gecko'
              }
              dont_allow(saved).change(anything, anything, anything)
            end

            it('is refused') { expect { run }.to unnamed }
          end

          describe 'with a list filter' do
            let(:words) { %w[ls timeout 5] }

            before do
              dont_allow(saved).change(anything, anything, anything)
              mock(Terminal).warn(Usage::TEXT)
              mock(Terminal).exit(1) { raise SystemExit }
            end

            it('is the usage') { status }
          end
        end
      end
    end
  end
end
