require_relative '../../spec_helper'
require_relative '../../../lib/dude/claude/agents'
require_relative '../../../lib/dude/claude/cli'

module Dude
  module Claude
    describe Agents do
      let(:sut) { described_class.new }
      let(:status) { Object.new }

      before { stub(status).success? { true } }

      context 'when claude exits with an error and prints a list' do
        let(:go) { sut.rows('--all') }
        let(:failed) { Object.new }

        before do
          stub(failed).success? { false }
          stub(Shell).capture2(
            'claude', 'agents', '--all', '--json'
          ) { ['[]', failed] }
        end

        it('raises Missing') do
          expect { go }.to raise_error(Failure::Missing)
        end
      end

      context 'when claude is not on the PATH' do
        let(:go) { sut.rows }

        before do
          stub(Shell).capture2('claude', 'agents', '--json') { nil }
        end

        it('raises Missing') do
          expect { go }.to raise_error(Failure::Missing)
        end
      end

      context 'when claude prints text on two lines' do
        let(:go) { sut.rows('--all') }

        before do
          stub(Shell).capture2(
            'claude', 'agents', '--all', '--json'
          ) do
            ["oops\nmore\n", status]
          end
        end

        it('raises Missing') do
          expect { go }.to raise_error(Failure::Missing, 'oops more')
        end
      end

      context 'when claude prints nothing' do
        let(:go) { sut.rows('--all') }
        let(:text) { 'claude agents failed' }

        before do
          stub(Shell).capture2(
            'claude', 'agents', '--all', '--json'
          ) do
            ['', status]
          end
        end

        it('raises Missing') do
          expect { go }.to raise_error(Failure::Missing, text)
        end
      end

      context 'when a row has no pid or a null pid' do
        let(:out) {
          JSON.generate(
            [
              { 'name' => 'wren', 'state' => 'blocked' },
              { 'name' => 'lark', 'pid' => nil },
              { 'name' => 'tern', 'pid' => 7 }
            ]
          )
        }
        let(:names) { sut.rows.map { |row| row['name'] } }
        let(:all) { sut.rows('--all') }

        before do
          stub(Shell).capture2(
            'claude', 'agents', '--json'
          ) { [out, status] }
          stub(Shell).capture2(
            'claude', 'agents', '--all', '--json'
          ) { [out, status] }
        end

        it('leaves out the rows with no pid') { expect(names).to eq(['tern']) }
        it('keeps every row with --all') { expect(all.size).to eq(3) }
      end
    end
  end
end
