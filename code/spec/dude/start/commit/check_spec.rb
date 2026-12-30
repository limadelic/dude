require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/start/commit/check'

module Dude
  module Start
    module Commit
      describe Check, '#pass?' do
        let(:status) { Object.new }
        let(:command) { %w[rspec spec/foo_spec.rb] }
        let(:failed) { 'cannot run rspec spec/foo_spec.rb' }
        let(:text) { "1 failure\n" }
        let(:sut) { described_class.new(command) }
        let(:run) { sut.pass? }

        before do
          @stdout = $stdout
          @stderr = $stderr
          $stdout = StringIO.new
          $stderr = StringIO.new
        end

        after do
          $stdout = @stdout
          $stderr = @stderr
        end

        def quietly
          sut.pass?
        rescue SystemExit
        end

        context 'when the command exits 0' do
          let(:text) { "1 example, 0 failures\n" }

          before do
            mock(Shell).capture2e(*command) { [text, status] }
            stub(status).exitstatus { 0 }
          end

          it('passes') { expect(run).to eq true }
          it('prints nothing') { expect { run }.not_to output.to_stdout }
        end

        context 'when the command exits 1' do
          before do
            mock(Shell).capture2e(*command) { [text, status] }
            stub(status).exitstatus { 1 }
          end

          it('fails') { expect(run).to eq false }
          it('prints the output') { expect { run }.to output(text).to_stdout }
        end

        context 'when the command cannot start' do
          before { mock(Shell).capture2e(*command) { nil } }

          it('aborts on no run') do
            expect { run }.to raise_error(SystemExit, failed)
          end
        end

        context 'when the exit status is 2' do
          let(:text) { "usage error\n" }

          before do
            mock(Shell).capture2e(*command) { [text, status] }
            stub(status).exitstatus { 2 }
          end

          it('exits 2') { expect { run }.to raise_error(SystemExit, failed) }
          it('prints the output before the failure') do
            expect { quietly }.to output(text).to_stdout
          end
        end

        context 'when the exit status is 127' do
          let(:text) { "rspec: command not found\n" }

          before do
            mock(Shell).capture2e(*command) { [text, status] }
            stub(status).exitstatus { 127 }
          end

          it('aborts on 127') do
            expect { run }.to raise_error(SystemExit, failed)
          end
          it('prints the output before the failure') do
            expect { quietly }.to output(text).to_stdout
          end
        end

        context 'when the command is killed by a signal' do
          let(:text) { "Terminated\n" }

          before do
            mock(Shell).capture2e(*command) { [text, status] }
            stub(status).exitstatus { nil }
          end

          it('aborts on nil') do
            expect { run }.to raise_error(SystemExit, failed)
          end
          it('prints the output before the failure') do
            expect { quietly }.to output(text).to_stdout
          end
        end
      end
    end
  end
end
