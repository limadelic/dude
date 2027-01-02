require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/grammar/names/default_name'

module Dude
  module Interface
    module Grammar
      describe Names::DefaultName do
        let(:sut) { described_class }
        let(:solo) { Filters::Filter.new('solo', 'dune', false) }

        def sentence(command, words: [], terms: [])
          double = Object.new
          stub(double).command { command }
          stub(double).words { words }
          stub(double).terms { terms }
          double
        end

        def session(id) = stub(Env).session { id }

        describe '.words' do
          context 'with a term' do
            let(:got) { sut.words(sentence('on', terms: [solo]), %w[a]) }

            it('keeps the words') { expect(got).to eq(%w[a]) }
          end

          context 'with no term' do
            let(:got) { sut.words(sentence('on'), %w[a]) }

            it('adds the target') { expect(got).to eq(%w[a @ dude]) }
          end

          context 'in a session with off and no words' do
            let(:own) { Object.new }
            let(:got) { sut.words(sentence('off'), %w[a]) }

            before do
              session('sid')
              stub(own).name { 'otter' }
              stub(Claude::Session).current { own }
            end

            it('adds the own dude') { expect(got).to eq(%w[a @ otter]) }
          end
        end

        describe '.names?' do
          before { session(nil) }

          context 'with a term' do
            let(:got) { sut.names?(sentence('off', terms: [solo])) }

            it('does not name') { expect(got).to be(false) }
          end

          context 'with two terms' do
            let(:got) { sut.names?(sentence('on', terms: [solo, solo])) }

            it('does not name') { expect(got).to be(false) }
          end

          context 'with on and no words' do
            let(:got) { sut.names?(sentence('on')) }

            it('names') { expect(got).to be(true) }
          end

          context 'with on and a word' do
            let(:got) { sut.names?(sentence('on', words: %w[x])) }

            it('does not name') { expect(got).to be(false) }
          end

          context 'with -rm and no words' do
            let(:got) { sut.names?(sentence('-rm')) }

            it('names') { expect(got).to be(true) }
          end

          context 'in a shell with off and no words' do
            let(:got) { sut.names?(sentence('off')) }

            it('names') { expect(got).to be(true) }
          end

          context 'outside a shell with off' do
            before { session('sid') }

            let(:got) { sut.names?(sentence('off')) }

            it('names') { expect(got).to be(true) }
          end

          context 'in a shell with a command no rule covers' do
            let(:got) { sut.names?(sentence('ls')) }

            it('gives nil') { expect(got).to be_nil }
          end
        end

        describe '.shell_names?' do
          context 'with color and a word' do
            let(:got) { sut.shell_names?(sentence('color', words: %w[red])) }

            it('names') { expect(got).to be(true) }
          end

          context 'with color and two words' do
            let(:got) do
              sut.shell_names?(sentence('color', words: %w[red blue]))
            end

            it('names') { expect(got).to be(true) }
          end

          context 'with color and no word' do
            let(:got) { sut.shell_names?(sentence('color')) }

            it('does not name') { expect(got).to be(false) }
          end

          context 'with mv and one word' do
            let(:got) { sut.shell_names?(sentence('mv', words: %w[x])) }

            it('names') { expect(got).to be(true) }
          end

          context 'with mv and two words' do
            let(:got) { sut.shell_names?(sentence('mv', words: %w[x y])) }

            it('does not name') { expect(got).to be(false) }
          end

          context 'with rm and a word' do
            let(:got) { sut.shell_names?(sentence('rm', words: %w[x])) }

            it('does not name') { expect(got).to be(false) }
          end

          context 'with rm and no word' do
            let(:got) { sut.shell_names?(sentence('rm')) }

            it('names') { expect(got).to be(true) }
          end

          context 'with a command no rule covers' do
            let(:got) { sut.shell_names?(sentence('ls')) }

            it('gives nil') { expect(got).to be_nil }
          end
        end

        describe '.new_default?' do
          context 'with a command other than new' do
            let(:got) { sut.new_default?(sentence('off')) }

            it('is not a default') { expect(got).to be(false) }
          end

          context 'with new and a term' do
            let(:got) { sut.new_default?(sentence('new', terms: [solo])) }

            it('is not a default') { expect(got).to be(false) }
          end

          context 'with new and no words' do
            let(:got) { sut.new_default?(sentence('new')) }

            it('is a default') { expect(got).to be(true) }
          end

          context 'with new color and a color' do
            let(:got) do
              sut.new_default?(sentence('new', words: %w[color blue]))
            end

            it('is a default') { expect(got).to be(true) }
          end

          context 'with new color and a color and a word more' do
            let(:words) { %w[color blue x] }
            let(:got) { sut.new_default?(sentence('new', words: words)) }

            it('is not a default') { expect(got).to be(false) }
          end

          context 'with new color and a bad color' do
            let(:got) do
              sut.new_default?(sentence('new', words: %w[color nope]))
            end

            it('is not a default') { expect(got).to be(false) }
          end

          context 'with new color and no value' do
            let(:got) { sut.new_default?(sentence('new', words: %w[color])) }

            it('is not a default') { expect(got).to be(false) }
          end

          context 'with new and a name word' do
            let(:got) { sut.new_default?(sentence('new', words: %w[solo])) }

            it('is not a default') { expect(got).to be(false) }
          end

          context 'with new and two words that are no color' do
            let(:got) { sut.new_default?(sentence('new', words: %w[red blue])) }

            it('is not a default') { expect(got).to be(false) }
          end
        end

        describe '.target' do
          context 'in a shell' do
            before { session(nil) }

            it('is the default dude') { expect(sut.target).to eq %w[@ dude] }
          end
        end

        describe '.shell?' do
          context 'with no session' do
            before { session(nil) }

            it('is a shell') { expect(sut.shell?).to be(true) }
          end

          context 'with a session' do
            before { session('sid') }

            it('is not a shell') { expect(sut.shell?).to be(false) }
          end
        end
      end
    end
  end
end
