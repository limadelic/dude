require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/status_file'

module Dude
  module StatusLine
    describe StatusFile do
      let(:dir) { '/fixture/dude' }
      let(:path) { '/fixture/dude/status.json' }
      let(:temp) { "#{path}.tmp.#{Process.pid}" }
      let(:status) { { 'base' => 10 } }
      let(:text) { '{"base":10}' }

      describe '.load' do
        before { stub(Files).read(path, encoding: 'UTF-8') { text } }

        it 'returns the stored status' do
          expect(described_class.load(dir)).to eq('base' => 10)
        end

        context 'with no file' do
          before do
            stub(Files).read(path, encoding: 'UTF-8') { raise Files::Gone }
          end

          it 'returns an empty status' do
            expect(described_class.load(dir)).to eq({})
          end
        end

        context 'with a corrupt file' do
          let(:text) { '{"base":' }

          it 'returns an empty status' do
            expect(described_class.load(dir)).to eq({})
          end
        end
      end

      describe '.home' do
        before { stub(Env).home { '/fixture/home' } }

        it 'returns the claude folder of the user' do
          expect(described_class.home).to eq('/fixture/home/.claude')
        end
      end

      describe '.save writes the temp file' do
        before do
          mock(Files).write(temp, '{"base":10}')
          stub(Files).rename(anything, anything)
        end

        it 'writes the status as JSON to a temp file' do
          described_class.save(dir, status)
        end
      end

      describe '.save renames the temp file' do
        before do
          mock(Files).rename(temp, path)
          stub(Files).write(anything, anything)
        end

        it 'renames the temp file onto the status file' do
          described_class.save(dir, status)
        end
      end
    end
  end
end
