require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/cli'

module Dude
  module Helpers
    module Notes
      describe RecapCommand do
        let(:home) { '/fixture' }
        let(:stdin) { Object.new }
        let(:sut) { described_class.new }

        before { stub(Env).claude { "#{home}/.claude" } }
        let(:tty) { false }
        let(:line) { Object.new }
        let(:guard) { Object.new }
        let(:block) { Object.new }
        let(:local) { 'Your local: /fixture/silo/CLAUDE.local.md.' }
        let(:data) { { 'session_id' => 'sid', 'cwd' => '/' } }
        let(:input) { JSON.generate(data) }
        let(:refusal) { 'Blocked: nope' }
        let(:usage) do
          'dude recap  # Before a compact, save what you typed in the local ' \
      "(dude hooks on runs it)\n"
        end

        subject(:run) { sut.line }

        before do
          stub(stdin).tty? { tty }
          stub(Terminal).input { stdin }
        end

        def cli(argv) = described_class.start(argv)

        def exit_status
          yield
          0
        rescue SystemExit => error
          error.status
        end

        it('usage for a stray word') do
          expect_abort(usage) { sut.line('donny') }
        end

        context 'when stdin is a terminal' do
          let(:tty) { true }

          before { dont_allow(stdin).read }

          it('usage for dude recap') { expect_abort(usage) { cli([]) } }
          it('usage for dude recap line') do
            expect_abort(usage) { cli(['line']) }
          end
        end

        context 'when the guard runs on a terminal' do
          let(:tty) { true }
          subject(:run) { sut.guard }
          subject(:status) { exit_status { run } }

          before do
            stub(stdin).read { input }
            stub(Local::Gate::Guard).new(anything, anything) { guard }
            stub(guard).refusal { refusal }
            dont_allow(Terminal).warn
          end

          it('does not block') { expect(status).to eq(0) }
          it('prints nothing') { status }
        end

        context 'when it reads the pipe' do
          before { mock(stdin).read { '' } }

          it('reads the pipe') { run }
        end

        context 'when the pipe cannot be read' do
          before { stub(stdin).read { raise IOError } }

          it('gives nil when the pipe cannot be read') do
            expect(run).to eq nil
          end
        end

        context 'with broken local files' do
          [
            ['the job state is an array', TypeError],
            ['a session file is an array', TypeError],
            [
              'a session entry is a directory',
              SystemCallError.new('Is a directory', 21)
            ],
            ['a local row names a missing user', ArgumentError]
          ].each do |label, error|
            context "when #{label}" do
              before do
                stub(stdin).read { input }
                stub(Local::Block).new(anything, anything) { raise error }
                stub(Local::Gate::Guard).new(anything, anything) { raise error }
                dont_allow(Terminal).puts
              end

              it('prints nothing') { run }
              it('allows the call') do
                expect(exit_status { sut.guard }).to eq(0)
              end
            end
          end
        end

        context 'with a local row that names a missing user' do
          let(:cannot) do
            "Blocked: cannot resolve your local: user nosuchuser doesn't exist"
          end

          subject(:run) { sut.guard }
          subject(:status) { exit_status { run } }

          before do
            stub(stdin).read { input }
            mock(Local::Gate::Guard).new(data, '/fixture/.claude') { guard }
            stub(guard).refusal { cannot }
            mock(Terminal).warn(cannot)
          end

          it('blocks a write with status 2') { expect(status).to eq(2) }
          it('warns the refusal') { status }
        end

        context 'with a tool call that has no local' do
          subject(:run) { sut.guard }
          subject(:status) { exit_status { run } }

          before do
            stub(stdin).read { input }
            mock(Local::Gate::Guard).new(data, '/fixture/.claude') { guard }
            stub(guard).refusal { nil }
            dont_allow(Terminal).warn
          end

          it('allows the call with status 0') { expect(status).to eq(0) }
          it('prints nothing') { status }
        end

        context 'with the local stack stubbed' do
          let(:seat) { Object.new }

          before do
            stub(stdin).read { input }
            stub(Local::Recap::Seat).new(anything, claude: anything) { seat }
          end

          context 'when the line is built' do
            before do
              mock(Local::Block).new(data, '/fixture/.claude') { block }
              mock(Local::Recap::Line).new(data, block) { line }
              stub(line).call { local }
              mock(Local::Recap::Seat).new(
                'sid', claude: '/fixture/.claude'
              ) { seat }
              mock(seat).call
              mock(Terminal).puts(local)
            end

            it('prints the line') { run }
          end

          context 'when there is no line' do
            before do
              stub(Local::Block).new(anything, anything) { block }
              stub(Local::Recap::Line).new(anything, anything) { line }
              stub(line).call { nil }
              stub(seat).call
              dont_allow(Terminal).puts
            end

            it('prints nothing') { run }
          end

          context 'when the cwd is gone' do
            let(:input) { '{"cwd":"/fixture/gone"}' }

            before do
              stub(Local::Block).new(anything, anything) { block }
              stub(Local::Recap::Line).new(anything, anything) { line }
              stub(line).call { local }
              dont_allow(Terminal).puts
            end

            it('prints nothing') { run }
          end

          context 'when the work raises' do
            before do
              stub(Local::Block).new(anything, anything) { block }
              stub(Local::Recap::Line).new(anything, anything) { line }
              stub(line).call { raise 'boom' }
              dont_allow(Terminal).puts
            end

            it('prints nothing') { run }
            it('gives nil when the work raises') { expect(run).to eq nil }
          end

          context 'when the guard allows the tool call' do
            subject(:run) { sut.guard }
            subject(:status) { exit_status { run } }

            before do
              mock(Local::Gate::Guard).new(data, '/fixture/.claude') { guard }
              stub(guard).refusal { nil }
              dont_allow(Terminal).warn
            end

            it('prints nothing') { status }
          end

          context 'when the guard refuses the tool call' do
            subject(:run) { sut.guard }
            subject(:status) { exit_status { run } }

            before do
              mock(Local::Gate::Guard).new(data, '/fixture/.claude') { guard }
              stub(guard).refusal { refusal }
              mock(Terminal).warn(refusal)
            end

            it('exits with status 2') { expect(status).to eq(2) }
            it('warns the refusal') { status }
          end

          {
            'empty input' => '',
            'bad JSON' => '{"cwd":',
            'a JSON array' => '[]',
            'a JSON string' => '"/fixture/silo"',
            'no cwd' => '{"session_id":"sid"}',
            'a cwd that is not a string' => '{"cwd":5}',
            'a cwd that does not exist' => '{"cwd":"/fixture/gone"}'
          }.each do |label, text|
            context "when the input is #{label}" do
              let(:input) { text }

              subject(:run) { sut.guard }
              subject(:status) { exit_status { run } }

              before do
                stub(Local::Gate::Guard).new(anything, anything) { guard }
                stub(guard).refusal { refusal }
                dont_allow(Terminal).warn
              end

              it('exits without a refusal') { expect(status).to eq(0) }
              it('prints nothing') { status }
            end
          end
        end

        context 'with the default home' do
          let(:sut) { described_class.new }

          before do
            stub(stdin).read { input }
            mock(Local::Block).new(data, '/fixture/.claude') { block }
            mock(Local::Recap::Line).new(data, block) { line }
            stub(line).call { local }
            mock(Terminal).puts(local)
          end

          it('uses the user home') { run }
        end

        context 'with the default stdin' do
          let(:stdin) { $stdin }

          before do
            mock($stdin).read { input }
            mock(Local::Block).new(data, '/fixture/.claude') { block }
            mock(Local::Recap::Line).new(data, block) { line }
            stub(line).call { local }
            mock(Terminal).puts(local)
          end

          it('reads the pipe') { run }
        end

        describe '.recap' do
          subject(:run) { described_class.recap(input) }

          context 'with the user home' do
            before do
              mock(Local::Block).new(data, '/fixture/.claude') { block }
              mock(Local::Recap::Line).new(data, block) { line }
              stub(line).call { local }
              mock(Terminal).puts(local)
            end

            it('uses the user home') { run }
          end

          context 'when the work raises' do
            before do
              stub(Local::Block).new(anything, anything) { block }
              stub(Local::Recap::Line).new(anything, anything) { line }
              stub(line).call { raise 'boom' }
            end

            it('gives nil when the work raises') { expect(run).to eq nil }
          end
        end

        context 'when the hook source starts a new context' do
          subject(:run) { described_class.show(data) }

          let(:stored) do
            { 'base' => { 'sid' => 80, 'other' => 20 }, 'color' => 'red' }
          end

          let(:kept) { { 'base' => { 'other' => 20 }, 'color' => 'red' } }
          let(:source) { 'compact' }
          let(:data) do
            { 'session_id' => 'sid', 'cwd' => '/', 'source' => source }
          end

          before do
            stub(stdin).read { input }
            stub(StatusLine::StatusFile).home { '/fixture/.claude' }
            stub(StatusLine::StatusFile).load(anything) { stored.dup }
            stub(Local::Block).new(anything, anything) { block }
            stub(block).header { nil }
          end

          context 'when the source is compact' do
            before { mock(StatusLine::StatusFile).save(anything, kept) }

            it('removes the base and keeps the color') { run }
          end

          context 'when the source is compact and there is no status file' do
            let(:stored) { {} }

            before do
              mock(StatusLine::StatusFile).save(anything, anything).never
            end

            it('writes no status file') { run }
          end

          %w[startup clear].each do |label|
            context "when the source is #{label}" do
              let(:source) { label }

              before { mock(StatusLine::StatusFile).save(anything, kept) }

              it('removes the base and keeps the color') { run }
            end
          end

          context 'when the source is resume' do
            let(:source) { 'resume' }

            before do
              mock(StatusLine::StatusFile).save(anything, anything).never
            end

            it('keeps the base') { run }
          end
        end
      end
    end
  end
end
