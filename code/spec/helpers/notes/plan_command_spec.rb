require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/plan_command'

describe Dude::Helpers::Notes::PlanCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ lana plan matrix] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:plans) { ["- matrix: how it works, ~/.claude/plans/matrix.md\n"] }

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { ['lana'] }
    stub(Dude::Local::Resolver).path_of('lana') { '/data/lana/lana.md' }
    stub(Dude::Local::Body).new('/data/lana/lana.md', 'plans') do
      Struct.new(:lines).new(plans)
    end
  end

  describe '#call' do
    context 'with the id in the Plans' do
      before do
        stub(File).file?(anything) { true }
        stub(File).binread(anything) { "# how\n\nbytes\n" }
      end

      it 'prints the file as it is' do
        expect { sut.call }.to output("# how\n\nbytes\n").to_stdout
      end
    end

    context 'with an id that the Plans do not name' do
      let(:words) { %w[@ lana plan nope] }

      it 'fails with no plan named the id' do
        expect { sut.call }.to raise_error(SystemExit)
      end
    end

    context 'with a local that has no Plans' do
      let(:plans) { [] }

      it 'fails with no plan named the id' do
        expect { sut.call }
          .to raise_error(SystemExit)
          .and output(/no plan named matrix/).to_stderr
      end
    end

    context 'with no id' do
      let(:words) { %w[@ lana plan] }

      it 'prints the usage line and exits' do
        expect { sut.call }
          .to raise_error(SystemExit).and output(/Usage/).to_stderr
      end
    end

    context 'with rm as the id' do
      let(:words) { %w[@ lana plan rm] }
      let(:plans) { ["- rm: how the rm is run, ~/.claude/plans/rm.md\n"] }

      it 'reads rm as the id and not as the command' do
        stub(File).file?(anything) { true }
        stub(File).binread(anything) { "# rm\n" }
        expect { sut.call }.to output("# rm\n").to_stdout
      end
    end

    context 'with no name in the session of a dude' do
      let(:words) { %w[plan matrix] }

      it 'takes the plans of that dude' do
        stub(Dude::Grammar::SectionName).default { nil }
        stub(sut).caller_name { 'lana' }
        stub(File).file?(anything) { true }
        stub(File).binread(anything) { "# how\n" }
        expect { sut.call }.to output("# how\n").to_stdout
      end
    end

    context 'with no comma after the id' do
      let(:words) { %w[@ lana plan moon] }
      let(:plans) { ["- moon: /data/plans/moon.md\n"] }

      it 'takes the whole rest of the line as the path' do
        stub(File).file?('/data/plans/moon.md') { true }
        stub(File).binread('/data/plans/moon.md') { "# moon\n" }
        expect { sut.call }.to output("# moon\n").to_stdout
      end
    end

    context 'with a relative path' do
      let(:words) { %w[@ lana plan moon] }
      let(:plans) { ["- moon: plans/mars/moon.md\n"] }

      it 'reads the path from the folder of the local' do
        stub(File).file?('/data/lana/plans/mars/moon.md') { true }
        stub(File).binread('/data/lana/plans/mars/moon.md') { "# moon\n" }
        expect { sut.call }.to output("# moon\n").to_stdout
      end
    end

    context 'with a file that is not there' do
      it 'fails with the file shown with a tilde' do
        stub(File).file?(anything) { false }
        expect { sut.call }
          .to raise_error(SystemExit).and output(%r{no file at ~/}).to_stderr
      end
    end
  end
end
