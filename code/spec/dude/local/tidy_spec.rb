require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/tidy'

module Dude
  module Local
    describe Tidy do
      let(:text) { Object.new }
      let(:input) { { 'hook_event_name' => 'UserPromptSubmit' } }
      let(:body) { "- a\n" }
      let(:line) { described_class.new(input, text).line('/dew/local.md') }
      let(:order) do
        'the whole local with dude edit KEY WORDS, ' \
      'dude edit KEY off cuts a line: one short line per key, ' \
      'cut what is done or old, ' \
      'move the details of a dude to its local, 40 lines and 6 KB at most. ' \
      'Never cut or reword the riley line.'
      end
      let(:merge) do
        'Merge its New section into Todo and Rules, ' \
      "remove the New section and its heading, then tidy #{order}"
      end

      before { stub(text).read('/dew/local.md') { body } }

      context 'after a compact' do
        let(:input) { { 'source' => 'compact' } }

        it('orders the tidy') { expect(line).to eq("Tidy #{order}") }

        context 'with a New section' do
          let(:body) { "- a\n## New\n\n- b\n" }

          it('orders the merge first') { expect(line).to eq(merge) }
        end

        context 'with an empty New section' do
          let(:body) { "- a\n## New\n\n" }

          it('orders the tidy only') { expect(line).to eq("Tidy #{order}") }
        end

        context 'with an empty local' do
          let(:body) { '' }

          it('says nothing') { expect(line).to be_nil }
        end
      end

      context 'on a prompt under the cap' do
        let(:body) { "- a\n## New\n\n- b\n" }

        it('says nothing') { expect(line).to be_nil }

        context 'with a blank New section' do
          let(:body) { "- a\n## New\n\n" }

          it('says nothing') { expect(line).to be_nil }
        end
      end

      context 'on a prompt exactly at the cap' do
        let(:body) { "#{'x' * 6104}#{"\n" * 40}" }

        it('says nothing') { expect(line).to be_nil }
      end

      context 'on a prompt over by lines only' do
        let(:body) { "- a\n" * 41 }

        it 'gives the numbers and the order' do
          expect(line).to eq("It is 41 lines and 0.2 KB. Tidy #{order}")
        end
      end

      %w[startup resume clear].each do |source|
        context "on a #{source} over the cap" do
          let(:input) { { 'source' => source } }
          let(:body) { "- a\n" * 41 }
          let(:tidy) { "It is 41 lines and 0.2 KB. Tidy #{order}" }

          it('orders the tidy') { expect(line).to eq(tidy) }
        end
      end

      %w[startup resume clear].each do |source|
        context "on a #{source} under the cap" do
          let(:input) { { 'source' => source } }
          let(:body) { "Riley: x\n- dude local: Y\n- rulings: X\n" }

          it('says nothing') { expect(line).to be_nil }
        end
      end

      context 'on a prompt over by bytes only' do
        let(:body) { "#{'ñ' * 3072}\n" }

        it 'never reads as 6 KB' do
          expect(line).to eq("It is 1 lines and 6.1 KB. Tidy #{order}")
        end
      end
    end
  end
end
