require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/plan_command'

describe Dude::Helpers::Notes::PlanCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { ['@', 'lana', 'plan', id] }
  let(:id) { 'matrix' }
  let(:names) { ['lana'] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:file) { Object.new }
  let(:path) { '/data/lana/plans/matrix.md' }
  let(:there) { true }
  let(:text) { "# how\n" }
  let(:reader) { Object.new }
  let(:colors) { Object.new }

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).dude_names { names }
    stub(registry).roster { {} }
    stub(Dude::Helpers::Notes::PlanFile).new('lana', id) { file }
    stub(file).path { path }
    stub(File).file?(path) { there }
    stub(File).binread(path) { text }
  end

  def run = sut.call

  describe '#call' do
    context 'with the id in the Plans' do
      it 'prints the file as it is' do
        expect { sut.call }.to output(text).to_stdout
      end
    end

    context 'with an id that no plan names' do
      let(:id) { 'nope' }
      let(:path) { nil }
      let(:message) { 'failed: no plan named nope' }

      it 'aborts with no plan named the id' do
        expect { sut.call }.to raise_error(SystemExit, message)
      end
    end

    context 'with no id' do
      let(:words) { %w[@ lana plan] }

      it 'prints the usage line and exits' do
        expect { run }.to raise_error(SystemExit).and output(/Usage/).to_stderr
      end
    end

    context 'with rm as the id' do
      let(:id) { 'rm' }
      let(:text) { "# rm\n" }

      it 'reads rm as the id and not as the command' do
        expect { sut.call }.to output(text).to_stdout
      end
    end

    context 'with no name in the session of a dude' do
      let(:words) { %w[plan matrix] }
      let(:own) { Object.new }

      before do
        stub(Dude::Grammar::SectionName).default { nil }
        stub(Dude::Helpers::CallerLocal).new(registry) { own }
        stub(own).name { 'lana' }
        stub(own).path { '/data/lana/lana.md' }
      end

      it 'takes the plans of that dude' do
        expect { sut.call }.to output(text).to_stdout
      end
    end

    context 'with a file that is not there' do
      let(:there) { false }
      let(:path) { File.expand_path('~/.claude/plans/matrix.md') }
      let(:message) { 'failed: no file at ~/.claude/plans/matrix.md' }

      it 'aborts with the file shown with a tilde' do
        expect { sut.call }.to raise_error(SystemExit, message)
      end
    end

    context 'with two owners' do
      let(:names) { ['lana', 'mars'] }
      let(:mars) { Object.new }
      let(:mars_path) { '/data/mars/plans/matrix.md' }

      before do
        stub(Dude::Job::Reader).new { reader }
        stub(reader).call { [] }
        stub(Dude::Dudes::Lists::SessionColors).new([]) { colors }
        stub(colors).tint('lana', nil) { 'LANA' }
        stub(colors).tint('mars', nil) { 'MARS' }
        stub(Dude::Helpers::Notes::PlanFile).new('mars', id) { mars }
        stub(mars).path { mars_path }
        stub(File).file?(mars_path) { true }
        stub(File).binread(mars_path) { "# mars\n" }
      end

      it 'prints each file under its heading' do
        expect { sut.call }.to output("LANA\n# how\nMARS\n# mars\n").to_stdout
      end

      context 'with no file for one of them' do
        let(:out) { "LANA\n# how\nfailed: no file at #{mars_path}\n" }

        before { stub(File).file?(mars_path) { false } }

        it 'puts the failure with no heading for that owner' do
          expect { sut.call }.to output(out).to_stdout
        end
      end
    end
  end
end
