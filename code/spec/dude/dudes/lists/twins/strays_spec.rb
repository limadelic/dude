require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/lists/strays'

module Dude
  module Dudes
    module Lists
      describe Strays do
        before { stub(Files).realpath { |path| path.to_str } }

        def row(id, name = 'finch', cwd = '/fig')
          { 'name' => name, 'sessionId' => id, 'state' => 'idle', 'cwd' => cwd }
        end

        def job(id, cwd) = { sessionId: id, cwd: }

        def strays(rows, jobs = [], doms = ['/fig'])
          described_class.new(rows, jobs, doms).call
        end

        def stray(id, cwd)
          {
            'name' => 'finch', 'sessionId' => id, 'state' => 'idle',
            'cwd' => cwd
          }
        end

        let(:away) { [row('one', 'finch', '/away')] }

        it 'lists a session out of each dom as a stray' do
          expect(strays(away)).to eq [stray('one', '/away')]
        end

        it 'lists a session with no folder as a stray' do
          expect(strays([row('one', 'finch', nil)])).to eq [stray('one', nil)]
        end

        it 'has no stray for a session in a dom' do
          expect(strays([row('one')])).to eq []
        end

        it 'has no stray for a row in the real folder of a dom' do
          expect(strays([row('one', 'finch', '/real')], [], ['/real'])).to eq []
        end

        context 'with a job and a row in two folders' do
          let(:rows) { [row('one', 'finch', '/real')] }
          let(:jobs) { [job('one', '/away')] }

          it 'takes the job folder over the row folder' do
            expect(strays(rows, jobs, ['/real'])).to eq [stray('one', '/away')]
          end
        end

        context 'with a job in link form' do
          let(:rows) { [row('one', 'finch', '/away')] }
          let(:jobs) { [job('one', '/link')] }

          before { stub(Files).realpath('/link') { '/real' } }

          it 'has no stray for a job whose link is a dom' do
            expect(strays(rows, jobs, ['/real'])).to eq []
          end
        end

        context 'with a folder that is gone' do
          let(:gone) { [row('one', 'finch', '/gone')] }

          before { stub(Files).realpath('/gone') { raise Files::Gone } }

          it 'compares a gone folder by its text' do
            expect(strays(gone, [], ['/gone'])).to eq []
          end
        end

        context 'with a link that is no dom' do
          let(:rows) { [row('one', 'finch', '/link')] }

          before { stub(Files).realpath('/link') { '/real' } }

          it 'prints the cwd of a stray as given, not as its real folder' do
            expect(strays(rows)).to eq [stray('one', '/link')]
          end
        end

        context 'with a job in another folder' do
          let(:rows) { [row('one', 'finch', '/away'), row('two', 'wren')] }
          let(:jobs) do
            [
              { sessionId: 'one', cwd: '/fig' },
              { sessionId: 'two', cwd: '/gone' }
            ]
          end

          it 'takes the folder of the job before the folder of the row' do
            expect(strays(rows, jobs).map { _1['cwd'] }).to eq ['/gone']
          end
        end

        context 'with a job that has the session as its resume session' do
          let(:rows) { [row('one', 'finch', '/away')] }
          let(:jobs) do
            [{ sessionId: 'old', resumeSessionId: 'one', cwd: '/fig' }]
          end

          it 'takes the folder of the job found by its resume session' do
            expect(strays(rows, jobs)).to eq []
          end
        end
      end
    end
  end
end
