require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/grammar/names/at_name'
require_relative '../../../../../lib/dude/claude/cli'

module Dude
  module Interface
    module Grammar
      describe Names::AtName do
        def refuse(word)
          dont_allow(Claude::Cli).run(anything, anything)
          must_refuse("#{word} is a command, use @#{word}\n") do
            described_class.new(['new', word], %w[yolo]).special
          end
        end

        %w[rm off ls yolo].each do |word|
          it("refuses the bare word #{word} before any claude call") do
            refuse(word)
          end
        end

        def run(args) = described_class.new(args, %w[yolo])

        def value
          yield
        rescue Refusal => error
          error.message
        end

        {
          'takes minion with @ as minion of the dude' =>
            [[:head], %w[minion @dune.sage], %w[minion dune.sage]],
          'keeps off with @ as it was' =>
            [[:head], %w[off @dune.sage], %w[off @dune.sage]],
          'takes a @name after a filter word' =>
            [[:head], %w[solo @dune.sage], %w[solo dune.sage]],
          'strips the @ from the name of mv' =>
            [[:special], %w[mv @dune.sage], %w[mv dune.sage]],
          'bare mv after a name' =>
            [[:special], %w[@dune.sage off mv], %w[usage]],
          'name then mv' => [[:special], %w[@dune.sage mv], nil],
          'mv with no name first' => [[:special], %w[off dune.sage mv], nil],
          'mv, name, new' => [[:special], %w[mv @dune.sage new], nil],
          'name first' => [[:head], %w[@dune.sage off], %w[@ dune.sage off]],
          'lone @ kept' => [[:head], %w[yolo @], %w[yolo @]],
          'dashed name' => [[:head], %w[yolo @dune-sage], %w[usage]],
          'plain word name' => [[:name_of, 'dune-sage'], %w[yolo], 'dune-sage'],
          'keeps a quoted message whole' => [
            [:head], ['@dune.sage', 'all is green'],
            ['@', 'dune.sage', 'all is green']
          ],
          'keeps a message with a line end' => [
            [:head], ['@dune.sage', "a\nb c"], ['@', 'dune.sage', "a\nb c"]
          ]
        }.each do |name, (meth, args, wanted)|
          it(name) do
            expect(value { run(args).public_send(*meth) }).to eq(wanted)
          end
        end

        context 'with the breaks the sweep found' do
          let(:off) { run(%w[off @dune.sage]) }
          let(:lone) { run(%w[@dune.sage]) }
          let(:bad) { run(%w[@dune-sage off]) }
          let(:yolo) { run(%w[yolo]) }
          let(:letter) { run(%w[yolo @a]) }
          let(:inside) { run(%w[yolo dune@sage]) }

          it('leaves off with @ out of mv') { expect(off.special).to be_nil }
          it('splits a lone @name') { expect(lone.head).to eq(%w[@ dune.sage]) }
          it('gives usage for a bad name first') do
            expect(bad.head).to eq(%w[usage])
          end
          it('keeps a lone command word') { expect(yolo.head).to eq(%w[yolo]) }
          it('takes one letter') { expect(letter.head).to eq(%w[yolo a]) }
          it('keeps the @') { expect(inside.head).to eq(%w[yolo dune@sage]) }
        end

        context 'with the group and mv breaks the sweep found' do
          let(:at) { described_class.new(%w[yolo], %w[yolo]) }
          let(:mixed) { %w[@dune.sage off] }
          let(:stripped) { %w[dune.sage off] }
          let(:star) { %w[@dune*] }
          let(:one) { %w[@dune.sage] }
          let(:bare) { %w[dune.sage] }

          it('is not plain') { expect(at.plain?(%w[off yolo])).to eq(false) }
          it('marks a group with @') { expect(at.marked?(mixed)).to eq(true) }
          it('strips the @ of each word') do
            expect(at.strip(mixed)).to eq(stripped)
          end
          it('keeps the star of @dune*') { expect(at.strip(star)).to eq(star) }
          it('mv drops the @') { expect(at.mv_rest('mv', one)).to eq(bare) }
          it('mv_rest keeps rest') do
            expect(at.mv_rest('mv', mixed)).to eq(mixed)
          end
        end

        context 'with the new and mv names the sweep found' do
          let(:lone_new) { run(%w[new]) }
          let(:new_name) { value { run(%w[new @dune.sage]).special } }
          let(:new_bad) { value { run(%w[new @dune-sage]).special } }
          let(:new_rest) { value { run(%w[new @dune.sage solo]).special } }
          let(:mv_bad) { run(%w[mv @dune-sage]) }
          let(:rest_want) { %w[new dune.sage solo] }
          let(:nags) { run(%w[new nags]) }
          let(:dashed) { value { run(%w[mv -rm]).special } }

          def named_new(word) = value { run(['new', word]).special }

          it('keeps a lone new') { expect(lone_new.special).to eq(%w[new]) }
          it('takes the name') { expect(new_name).to eq(%w[new dune.sage]) }
          it('usage for a bad name') { expect(new_bad).to eq(%w[usage]) }
          it('keeps words after name') { expect(new_rest).to eq(rest_want) }
          it('usage for a bad mv name') do
            expect(mv_bad.special).to eq(%w[usage])
          end
          %w[solo fork dom color].each do |word|
            it("keeps #{word}") { expect(named_new(word)).to eq(['new', word]) }
          end
          it('refuses nags') { expect { nags.special }.to raise_error(Refusal) }
          it('does not refuse -rm') { expect(dashed).to eq(%w[mv -rm]) }
        end

        context 'with the head and command breaks the sweep found' do
          let(:shaped) { described_class.new(%w[mv @dune.sage], ['mv NAME']) }
          let(:quoted) { run(['yolo @dune.sage']) }
          let(:after) { run(%w[yolo @dune.sage solo]) }
          let(:mv_dune) { %w[mv dune.sage] }
          let(:yolo_dune) { %w[yolo dune.sage] }
          let(:after_want) { %w[yolo dune.sage solo] }

          it('takes mv NAME') { expect(shaped.head).to eq(mv_dune) }
          it('splits quoted words') { expect(quoted.head).to eq(yolo_dune) }
          it('keeps later words') { expect(after.head).to eq(after_want) }
        end
      end
    end
  end
end
