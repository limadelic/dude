require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/reply'

module Dude
  module Dudes
    module Talk
      describe Reply do
        let(:name) { 'wren' }
        let(:text) { 'run CronDelete with id c0ffee42' }
        let(:out) { reply_with(JSON.generate(success: true)) }
        let(:sut) { described_class.new(out, name, text) }

        def reply_with(body)
          use = {
            type: 'tool_use', id: 'c1', name: 'SendMessage',
            input: { to: name, message: text }
          }
          back = {
            type: 'tool_result', tool_use_id: 'c1', is_error: false,
            content: [{ type: 'text', text: body }]
          }
          [
            JSON.generate(type: 'assistant', message: { content: [use] }),
            JSON.generate(type: 'user', message: { content: [back] })
          ].join("\n")
        end

        context 'with a reply that proves the send' do
          it('is sent') { expect(sut.sent?).to be(true) }
        end

        context 'with a result that is a JSON array' do
          let(:out) { reply_with(JSON.generate([true])) }

          it('is no send') { expect(sut.sent?).to be(false) }
        end

        context 'with a success that is not true' do
          let(:out) { reply_with(JSON.generate(success: 'yes')) }

          it('is no send') { expect(sut.sent?).to be(false) }
        end

        context 'with a result that is prose' do
          let(:out) { reply_with('wrote "success":true') }

          it('is no send') { expect(sut.sent?).to be(false) }
        end

        context 'with a stream that has a line that is not json' do
          let(:out) { "#{reply_with(JSON.generate(success: true))}\nbroken" }

          it('is no send') { expect(sut.sent?).to be(false) }
        end
      end
    end
  end
end
