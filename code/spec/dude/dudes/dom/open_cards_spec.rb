require_relative '../../../spec_helper'
require 'dude/dudes/dom/open_cards'

module Dude
  module Dudes
    module Dom
      describe OpenCards do
        let(:folder) { '/h/w' }
        let(:sut) { described_class.new(folder, 'fig') }
        let(:args) do
          %w[gh issue list --state open --limit 1000 --json number,title,body]
        end
        let(:ok) { Object.new.tap { stub(_1).success?.with_no_args { true } } }
        let(:failed) do
          Object.new.tap { stub(_1).success?.with_no_args { false } }
        end
        let(:exists) { true }

        before { stub(Files).directory?(folder) { exists } }

        def abort_of(message)
          expect_abort(message) { sut.call }
        end

        context 'with no open card' do
          before do
            mock(Shell).capture3(*args, chdir: folder) { ['[]', '', ok] }
          end

          it('says no cards') { expect(sut.call).to eq 'no cards' }
        end

        context 'with an owner in backticks' do
          before do
            out = '[{"number":171,"title":"todos","body":"Owner: `code`."}]'
            mock(Shell).capture3(*args, chdir: folder) { [out, '', ok] }
          end

          let(:line) { '- #171: todos, code' }

          it('prints the owner') { expect(sut.call).to eq line }
        end

        context 'with a bold owner and an @ in backticks' do
          before do
            body = '**Owner:** `@code`, 1 of 50.'
            out = %([{"number":171,"title":"todos","body":"#{body}"}])
            mock(Shell).capture3(*args, chdir: folder) { [out, '', ok] }
          end

          it('drops the @') { expect(sut.call).to eq '- #171: todos, code' }
        end

        context 'with no owner line' do
          before do
            out = '[{"number":171,"title":"todos","body":"no owner here"}]'
            mock(Shell).capture3(*args, chdir: folder) { [out, '', ok] }
          end

          it('prints the title only') { expect(sut.call).to eq '- #171: todos' }
        end

        context 'with an owner that does not start a line' do
          before do
            out = '[{"number":171,"title":"todos","body":"see Owner: `code`"}]'
            mock(Shell).capture3(*args, chdir: folder) { [out, '', ok] }
          end

          it('prints the title only') { expect(sut.call).to eq '- #171: todos' }
        end

        context 'with a card that has no body' do
          before do
            out = '[{"number":171,"title":"todos","body":null}]'
            mock(Shell).capture3(*args, chdir: folder) { [out, '', ok] }
          end

          it('prints the title only') { expect(sut.call).to eq '- #171: todos' }
        end

        context 'with two cards' do
          before do
            out =
              '[{"number":2,"title":"b","body":""},{"number":1,"title":"a"}]'
            mock(Shell).capture3(*args, chdir: folder) { [out, '', ok] }
          end

          it('keeps the order of gh') do
            expect(sut.call).to eq "- #2: b\n- #1: a"
          end
        end

        context 'with no gh program' do
          before do
            stub(Shell).capture3(*args, chdir: folder) { nil }
          end

          it('says gh cannot run') { abort_of("cannot run gh\n") }
        end

        context 'with no folder' do
          let(:exists) { false }

          before { dont_allow(Shell).capture3(*args, chdir: folder) }

          it('says no folder at the path') { abort_of("no folder at /h/w\n") }
        end

        context 'when gh fails' do
          before do
            err = "no repo\nrun gh repo set-default"
            mock(Shell).capture3(*args, chdir: folder) { ['', err, failed] }
          end

          it('one line of gh') do
            abort_of("cannot read the cards of fig: no repo\n")
          end
        end
      end
    end
  end
end
