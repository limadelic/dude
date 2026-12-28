require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/writer'

module Dude
  module Local
    module Recap
      describe Writer do
        let(:path) { '/h/CLAUDE.local.md' }
        let(:target) { path }
        let(:writable) { true }
        let(:block) { Object.new }
        let(:merge) { Object.new }
        let(:disk) { Object.new }
        let(:sut) { described_class.new(merge, block, disk:) }
        let(:rows) { ["- sale at nune\n", "- tide at noon\n"] }
        let(:old) do
          "## Locals\n- sage: x\n\n## Riley\n- riley: keep it\n\n" \
    "## Todo\n- todo: one\n\n## Rules\n- rule: two\n"
        end
        let(:added) { "\n## New\n\n- sale at nune\n- tide at noon\n" }
        let(:wanted) { old + added }

        before do
          stub(block).path { path }
          stub(block).writable? { writable }
          stub(merge).rows { rows }
          stub(disk).target(path) { target }
          stub(disk).read(target) { old }
        end

        context 'with a local' do
          before { mock(disk).replace(target, wanted) }

          it('adds the New section at the end') { expect(sut.call).to be(true) }

          context 'when a message has more lines' do
            let(:rows) { ["- sale\n  at nune\n  \n  tide\n"] }
            let(:wanted) { "#{old}\n## New\n\n- sale\n  at nune\n  \n  tide\n" }

            it('writes them as given') { expect(sut.call).to be(true) }
          end

          context 'when a message has a Rules heading' do
            let(:old) { "## Riley\n- riley: keep it\n" }
            let(:rows) { ["- sale\n  ## Rules\n  - x\n"] }
            let(:wanted) { "#{old}\n## New\n\n- sale\n  ## Rules\n  - x\n" }

            it('does not make that line a heading') do
              expect(sut.call).to be(true)
            end
          end

          context 'when the local has a bad byte' do
            let(:old) { "- luz 🌞\n- \xFF\n".b }
            let(:rows) { ["- marea 🌊\n"] }
            let(:wanted) { "- luz 🌞\n- \xFF\n\n## New\n\n- marea 🌊\n".b }

            it('keeps each old byte') { expect(sut.call).to be(true) }
          end

          context 'when New is already there' do
            let(:old) do
              "## Riley\n- riley: keep it\n\n## New\n\n- first\n\n" \
        "## Rules\n- rule: two\n"
            end
            let(:wanted) do
              "## Riley\n- riley: keep it\n\n## New\n\n- first\n" \
        "- sale at nune\n- tide at noon\n\n## Rules\n- rule: two\n"
            end

            it('adds before the next section') { expect(sut.call).to be(true) }
          end

          context 'when New is the last section' do
            let(:old) { "## Rules\n- rule: two\n\n## New\n- first\n" }
            let(:wanted) { old + "- sale at nune\n- tide at noon\n" }

            it('adds the items after the old ones') do
              expect(sut.call).to be(true)
            end
          end

          context 'when the file has no newline at its end' do
            let(:old) { "## Rules\n- rule: two" }
            let(:wanted) do
              "## Rules\n- rule: two\n\n## New\n\n- sale at nune\n" \
          "- tide at noon\n"
            end

            it('gives it one before the New section') do
              expect(sut.call).to be(true)
            end
          end

          context 'when the local is empty' do
            let(:old) { ''.b }
            let(:wanted) { "## New\n\n- sale at nune\n- tide at noon\n" }

            it('makes it with only the New section') do
              expect(sut.call).to be(true)
            end
          end

          context 'when the local has a level one New' do
            let(:old) { "# New\n- first\n" }
            let(:wanted) do
              old + "\n## New\n\n- sale at nune\n- tide at noon\n"
            end

            it('adds a level two New section') { expect(sut.call).to be(true) }
          end

          context 'when the local is a link' do
            let(:target) { '/h/target.local.md' }

            it('writes the target of the link') { expect(sut.call).to be(true) }
          end
        end

        context 'when the write fails' do
          before { mock(disk).replace(path, wanted) { raise Files::Refused } }

          it('gives false when the write fails') do
            expect(sut.call).to be(false)
          end
        end

        context 'when there are no rows' do
          let(:rows) { [] }

          before { dont_allow(disk).replace }

          it('gives false with no rows') { expect(sut.call).to be(false) }
        end

        context 'when the local is not writable' do
          let(:writable) { false }

          before { dont_allow(disk).replace }

          it('gives false when not writable') { expect(sut.call).to be(false) }
        end

        context 'with the default disk' do
          let(:sut) { described_class.new(merge, block) }

          before do
            mock(Disk).new { disk }
            stub(disk).replace(path, wanted)
          end

          it('takes its disk from the real class') do
            expect(sut.call).to be(true)
          end
        end
      end
    end
  end
end
