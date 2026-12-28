require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  class Minion
    describe Model do
      def allowed(asked, text) = described_class.new(asked, text).allowed?

      def on(model) = "---\nname: walter\nmodel: #{model}\n---\nbody\n"

      context 'with no file' do
        it('allows haiku') { expect(allowed('haiku', '')).to be true }

        it 'allows claude-haiku' do
          expect(allowed('claude-haiku-5-5', '')).to be true
        end

        it('refuses sonnet') { expect(allowed('sonnet', '')).to be_falsy }
        it('refuses opus') { expect(allowed('opus', '')).to be_falsy }

        it 'refuses claude-opus' do
          expect(allowed('claude-opus-5-6', '')).to be_falsy
        end

        it('refuses no model') { expect(allowed(nil, '')).to be_falsy }
      end

      context 'with a file that cannot be read' do
        it('allows no model') { expect(allowed(nil, nil)).to be true }
      end

      context 'with a file that has no model line' do
        let(:text) { "---\nname: walter\n---\nmodel: haiku\n" }

        it('refuses no model') { expect(allowed(nil, text)).to be_falsy }
      end

      context 'with a file on haiku' do
        it('allows no model') { expect(allowed(nil, on('haiku'))).to be true }
        it('refuses opus') { expect(allowed('opus', on('haiku'))).to be_falsy }

        it 'refuses claude-opus' do
          expect(allowed('claude-opus-5-6', on('haiku'))).to be_falsy
        end
      end

      context 'with a file on claude-haiku' do
        let(:text) { on('claude-haiku-5-5') }

        it('allows no model') { expect(allowed(nil, text)).to be true }
      end

      context 'with a file on sonnet' do
        it('allows haiku') { expect(allowed('haiku', on('sonnet'))).to be true }
        it('refuses no model') do
          expect(allowed(nil, on('sonnet'))).to be_falsy
        end
        it('refuses opus') { expect(allowed('opus', on('sonnet'))).to be_falsy }
      end

      context 'with a file on opus' do
        it('allows no model') { expect(allowed(nil, on('opus'))).to be true }
        it('allows opus') { expect(allowed('opus', on('opus'))).to be true }
        it('refuses sonnet') do
          expect(allowed('sonnet', on('opus'))).to be_falsy
        end
      end

      context 'with a file on claude-opus' do
        let(:text) { on('claude-opus-5-6') }

        it 'allows claude-opus' do
          expect(allowed('claude-opus-5-6', text)).to be true
        end
      end
    end
  end
end
