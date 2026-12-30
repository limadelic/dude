require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/bar/snapshot'

module Dude
  module Interface
    describe Bar::Snapshot, '.save' do
      let(:session) { { 'session_id' => 'abc-123' } }
      let(:models) { { 'counts' => { 'opus' => 2 } } }
      let(:args) { [session, '{"a":1}', 180_000, { 'turns' => 2 }, '/bars'] }
      let(:save) { described_class.save(*args) }
      let(:save_models) { described_class.save(*args, models:) }
      let(:snapshot) do
        {
          'input' => '{"a":1}', 'window' => 180_000,
          'log' => { 'turns' => 2 }, 'models' => {}
        }
      end

      context 'with a session id' do
        context 'when it is saved' do
          before { mock(Files).save('/bars/abc-123.json', snapshot) }

          it('writes the snapshot under the session id') { save }
        end

        context 'when models are given' do
          before do
            mock(Files).save(
              '/bars/abc-123.json', snapshot.merge('models' => models)
            )
          end

          it('writes the models state under its own key') { save_models }
        end

        context 'when the write fails' do
          let(:saved) { save }

          before do
            stub(Files).save('/bars/abc-123.json', snapshot) do
              raise SystemCallError.new('Not a directory', 20)
            end
          end

          it('returns nil') { expect(saved).to be_nil }
        end
      end

      context 'with a session id that has a dot' do
        let(:session) { { 'session_id' => '../x' } }

        before { dont_allow(Files).save }

        it('writes nothing') { save }
      end

      context 'with a session id that is no string' do
        let(:session) { { 'session_id' => 7 } }

        before { dont_allow(Files).save }

        it('writes nothing') { save }
      end

      context 'without a session' do
        let(:session) { nil }

        before { dont_allow(Files).save }

        it('writes nothing') { save }
      end

      context 'with no files given' do
        before { mock(Files).save('/bars/abc-123.json', snapshot) }

        it('writes through Files') { described_class.save(*args) }
      end
    end
  end
end

module Dude
  module Interface
    describe Bar::Snapshot, '.read' do
      let(:read) { described_class.read('abc-123', '/bars') }
      let(:file) { '/bars/abc-123.json' }

      def text_is(text)
        stub(Files).text(file, encoding: 'UTF-8') { text }
      end

      context 'with a saved session' do
        context 'when the file has the snapshot' do
          let(:data) { { 'input' => '{}' } }

          before { text_is(JSON.generate(data)) }

          it('reads the saved snapshot') { expect(read).to eq(data) }
        end

        context 'when the file is not there' do
          before { text_is(nil) }

          it('reads nothing') { expect(read).to be_nil }
        end

        context 'when the file is broken' do
          before { text_is('{ nope') }

          it('reads nothing') { expect(read).to be_nil }
        end

        context 'when the file cannot be read' do
          before { text_is(nil) }

          it('reads nothing') { expect(read).to be_nil }
        end
      end

      context 'with no files given' do
        before do
          stub(Files).text(file, encoding: 'UTF-8') do
            JSON.generate('input' => '{}')
          end
        end

        let(:read) { described_class.read('abc-123', '/bars') }

        it('reads through Files') { expect(read).to eq('input' => '{}') }
      end

      context 'with an invalid id' do
        let(:read) { described_class.read('../x', '/bars') }

        before { dont_allow(Files).text }

        it('reads nothing') { expect(read).to be_nil }
      end
    end
  end
end
