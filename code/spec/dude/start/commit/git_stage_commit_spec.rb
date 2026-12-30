require_relative '../../../spec_helper'
require_relative "../../../../lib/dude/start/commit/git_stage_commit"

module Dude
  module Start
    module Commit
      describe GitStageCommit, '#execute' do
        let(:failed) { 'cannot commit foo.rb' }
        let(:run) { sut.execute }

        before do
          @stderr = $stderr
          $stderr = StringIO.new
        end

        after { $stderr = @stderr }

        context 'with single file' do
          let(:sut) { described_class.new(%w[lib/foo.rb]) }

          before do
            mock(Shell).run('git', 'add', '--', 'lib/foo.rb') { true }.ordered
            mock(Shell).run(
              'git', 'commit', '-m', 'TCR: foo.rb', '--', 'lib/foo.rb'
            ) { true }.ordered
          end

          it('stages the file and commits it under its name') { sut.execute }
        end

        context 'with two files' do
          let(:sut) { described_class.new(%w[lib/foo.rb lib/bar.rb]) }

          before do
            mock(Shell).run(
              'git', 'add', '--', 'lib/foo.rb', 'lib/bar.rb'
            ) { true }.ordered
            mock(Shell).run(
              'git', 'commit', '-m', 'TCR: foo.rb, bar.rb', '--',
              'lib/foo.rb', 'lib/bar.rb'
            ) { true }.ordered
          end

          it('stages both files then commits them in the order given') do
            sut.execute
          end
        end

        context 'when git add fails' do
          let(:sut) { described_class.new(%w[lib/foo.rb]) }

          before do
            mock(Shell).run('git', 'add', '--', 'lib/foo.rb') { false }
            dont_allow(Shell).run(
              'git', 'commit', '-m', 'TCR: foo.rb', '--', 'lib/foo.rb'
            )
          end

          it('aborts on add') do
            expect { run }.to raise_error(SystemExit, failed)
          end
        end

        context 'when git commit fails' do
          let(:sut) { described_class.new(%w[lib/foo.rb]) }

          before do
            mock(Shell).run('git', 'add', '--', 'lib/foo.rb') { true }.ordered
            mock(Shell).run(
              'git', 'commit', '-m', 'TCR: foo.rb', '--', 'lib/foo.rb'
            ) { false }.ordered
          end

          it('aborts on commit') do
            expect { run }.to raise_error(SystemExit, failed)
          end
        end
      end
    end
  end
end
