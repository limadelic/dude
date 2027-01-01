require_relative '../../../../spec_helper'
require 'dude/interface/commands/acts/migos_each'

module Dude
  module Interface
    module Commands
      module Acts
        describe MigosEach do
          let(:sut) { described_class.new(names, words, registry, runner) }
          let(:run) { sut.call }
          let(:registry) { Object.new }

          before { stub(registry).roster { {} } }
          let(:runner) { Object.new }
          let(:kite) { Object.new }
          let(:wren) { Object.new }
          let(:names) { %w[wren kite] }

          describe 'with a command' do
            let(:words) { %w[todo] }

            before do
              stub(runner).new(['@', 'wren', 'todo'], registry) { wren }
              stub(runner).new(['@', 'kite', 'todo'], registry) { kite }
              mock(wren).call
              mock(kite).call
            end

            it('runs it in the typed order') { run }
          end

          describe 'with color and no word' do
            let(:words) { %w[color] }

            before do
              stub(runner).new(['@', 'wren', 'color'], registry) { wren }
              stub(runner).new(['@', 'kite', 'color'], registry) { kite }
              stub(wren).call
              stub(kite).call
              stub(Notes::SectionCommand).heading('wren', nil) { 'WREN' }
              stub(Notes::SectionCommand).heading('kite', nil) { 'KITE' }
              mock(Terminal).puts('WREN')
              mock(Terminal).puts('KITE')
            end

            it('names each migo in its color') { run }
          end

          describe 'with timeout and no word' do
            let(:words) { %w[timeout] }

            before do
              stub(runner).new(['@', 'wren', 'timeout'], registry) { wren }
              stub(runner).new(['@', 'kite', 'timeout'], registry) { kite }
              stub(wren).call
              stub(kite).call
              stub(Notes::SectionCommand).heading('wren', nil) { 'WREN' }
              stub(Notes::SectionCommand).heading('kite', nil) { 'KITE' }
              mock(Terminal).puts('WREN')
              mock(Terminal).puts('KITE')
            end

            it('names each migo in its color') { run }
          end

          describe 'with a word that is no command' do
            let(:words) { %w[grow] }

            before { dont_allow(runner).new(anything, anything) }

            let(:text) { 'grow does not run for migos, type: dude migos todo' }

            it('is refused') { expect { run }.to raise_error(Refusal, text) }
          end

          describe 'with a set word' do
            let(:text) { 'all does not run for migos, type: dude migos todo' }

            before { dont_allow(runner).new(anything, anything) }

            describe('all') do
              let(:words) { %w[all] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('dom') do
              let(:words) { %w[dom reef todo] }
              let(:text) do
                'dom reef todo does not run for migos, type: dude migos todo'
              end

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('ls') do
              let(:words) { %w[ls] }
              let(:text) { 'ls does not run for migos, type: dude migos todo' }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end
          end

          describe 'with a word that changes a dude' do
            let(:tail) { 'does not run for migos, type: dude migos todo' }
            let(:text) { "#{words.join(' ')} #{tail}" }

            before { dont_allow(runner).new(anything, anything) }

            describe('rm') do
              let(:words) { %w[rm] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('off') do
              let(:words) { %w[off] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('mv robin') do
              let(:words) { %w[mv robin] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('new robin') do
              let(:words) { %w[new robin] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('-rm') do
              let(:words) { %w[-rm] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('migos') do
              let(:words) { %w[migos] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('todos rm 1') do
              let(:words) { %w[todos rm 1] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('todos set 1 wren') do
              let(:words) { %w[todos set 1 wren] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end

            describe('nags rm 1') do
              let(:words) { %w[nags rm 1] }

              it('is refused') { expect { run }.to raise_error(Refusal, text) }
            end
          end

          describe 'with a bare cat' do
            let(:words) { %w[cat] }
            let(:text) { 'cat does not run for migos, type: dude migos todo' }

            before { dont_allow(runner).new(anything, anything) }

            it('is refused') { expect { run }.to raise_error(Refusal, text) }
          end

          describe 'with cat and a word' do
            let(:words) { %w[cat todos] }
            let(:text) do
              'cat todos does not run for migos, type: dude migos todo'
            end

            before { dont_allow(runner).new(anything, anything) }

            it('is refused') { expect { run }.to raise_error(Refusal, text) }
          end

          describe 'with a migo that refuses' do
            let(:words) { %w[todo] }

            before do
              stub(runner).new(['@', 'wren', 'todo'], registry) { wren }
              stub(runner).new(['@', 'kite', 'todo'], registry) { kite }
              stub(wren).call { raise Refusal, 'no wren' }
              mock(kite).call
              mock(Terminal).puts('no wren')
              mock(Terminal).exit(1) { raise SystemExit }
            end

            it('exits 1') { expect { run }.to raise_error(SystemExit) }
          end
        end
      end
    end
  end
end
