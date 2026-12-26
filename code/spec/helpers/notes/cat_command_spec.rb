require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/cat_command'
require_relative '../../../lib/dude/helpers/notes/section_command'

describe Dude::Helpers::Notes::CatCommand do
  include RR::DSL

  let(:sut) { described_class.new(['cat'], registry) }
  let(:registry) { Object.new }
  let(:session) { Object.new }
  let(:caller_name) { 'wren' }
  let(:roster) { { 'wren' => { 'dom' => 'fig', 'type' => 'solo' } } }
  let(:local) { '/home/fig/.claude/silos/wren/CLAUDE.local.md' }

  before do
    stub(registry).roster { roster }
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'sid' }
    stub(Dude::Local::Session).new { session }
    stub(session).name { caller_name }
  end

  describe '#call' do
    context 'when the verb is a section' do
      let(:sut) { described_class.new(%w[cat todo], registry) }
      let(:section) { Object.new }

      before { stub(Dude::Helpers::Notes::SectionCommand).new(['todo'], registry) { section } }

      it 'runs the section verb on the caller' do
        mock(section).call
        sut.call
      end

      context 'with filter words after the verb' do
        let(:sut) { described_class.new(%w[cat todo @ wren], registry) }

        before { mock(Dude::Helpers::Notes::SectionCommand).new(%w[todo @ wren], registry) { section } }

        it 'passes the filter words on to the section verb' do
          mock(section).call
          sut.call
        end
      end
    end

    context 'when the verb is not a section' do
      let(:sut) { described_class.new(%w[cat dom fig], registry) }

      it 'warns the usage in one line and exits with 1' do
        expect_abort("Usage: dude FILTERS [COMMAND]\n") { sut.call }
      end
    end

    context 'when the caller has a row' do
      before { stub(Dude::Local::Resolver).path_of('wren') { local } }

      context 'and a local file' do
        before { stub(File).exist?(local) { true } }

        it 'prints the whole local of the caller' do
          mock(Dude::Local::Text).read(local) { "# wren\n\n## Rules\n" }
          expect { sut.call }.to output("# wren\n\n## Rules\n").to_stdout
        end
      end

      context 'and no local file' do
        before { stub(File).exist?(local) { false } }

        it 'aborts with the ask for a row' do
          expect_abort(
            "No local for wren: ask dude to add your row.\n"
          ) { sut.call }
        end
      end
    end

    context 'when the caller has no row' do
      let(:caller_name) { nil }
      let(:files) do
        {
          '/home/fig/.claude/CLAUDE.md' => "Home rule\n",
          '/home/fig/.claude/CLAUDE.local.md' => "Home local\n",
          '/home/fig/work/CLAUDE.local.md' => "Work local\n",
          '/home/fig/work/plot/bed/CLAUDE.md' => "Bed rule\n"
        }
      end

      before do
        stub(Dir).home { '/home/fig' }
        stub(Dir).pwd { '/home/fig/work/plot/bed' }
        stub(File).file? { |path| files.key?(path) }
        stub(Dude::Local::Text).read { |path| files.fetch(path) }
      end

      it 'prints the files Claude loads, home first, then root to cwd' do
        expect { sut.call }.to output(
          "Contents of /home/fig/.claude/CLAUDE.md:\nHome rule\n\n" \
          "Contents of /home/fig/.claude/CLAUDE.local.md:\nHome local\n\n" \
          "Contents of /home/fig/work/CLAUDE.local.md:\nWork local\n\n" \
          "Contents of /home/fig/work/plot/bed/CLAUDE.md:\nBed rule\n\n"
        ).to_stdout
      end

      context 'when the cwd is inside the home .claude folder' do
        before { stub(Dir).pwd { '/home/fig/.claude' } }

        it 'prints each file once' do
          expect { sut.call }.to output(
            "Contents of /home/fig/.claude/CLAUDE.md:\nHome rule\n\n" \
            "Contents of /home/fig/.claude/CLAUDE.local.md:\nHome local\n\n"
          ).to_stdout
        end
      end

      context 'when no file exists' do
        let(:files) { {} }

        it 'prints nothing and does not exit' do
          expect { sut.call }.to output('').to_stdout
        end
      end
    end

    context 'when the session id has no row' do
      let(:caller_name) { 'moth' }
      let(:files) { {} }

      before do
        stub(Dir).home { '/home/fig' }
        stub(Dir).pwd { '/home/fig' }
        stub(File).file? { |path| files.key?(path) }
      end

      it 'prints the chain instead of a local' do
        expect { sut.call }.to output('').to_stdout
      end
    end
  end
end
