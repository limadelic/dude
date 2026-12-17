require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/guard'

describe Dude::Local::Guard do
  include RR::DSL

  let(:sut) { described_class.new(input, claude) }
  let(:claude) { '/fixture/.claude' }
  let(:cwd) { '/fixture/silo' }
  let(:own) { '/fixture/silo/CLAUDE.local.local.md' }
  let(:other) { '/fixture/kent/CLAUDE.local.md' }
  let(:input) { call_tool('Write', 'file_path' => other) }
  let(:resolver) { Object.new }
  let(:blocked) do
    "Blocked: you can only write your own local: #{own}. " \
      "Send the line to the silo that owns #{other}."
  end

  before do
    stub(Dude::Local::Resolver).new(input, claude) { resolver }
    stub(resolver).path { own }
    stub(File).exist?(anything) { true }
    stub(File).realpath(anything) { |path| path }
  end

  def call_tool(tool_name, tool_input)
    { 'cwd' => cwd, 'tool_name' => tool_name, 'tool_input' => tool_input }
  end

  def bash(command)
    call_tool('Bash', 'command' => command)
  end

  describe '#refusal' do
    context 'when a tool writes another local' do
      it 'refuses the write' do
        expect(sut.refusal).to eq(blocked)
      end
    end

    context 'when the write is to its own local' do
      let(:input) { call_tool('Write', 'file_path' => own) }

      it 'allows the write' do
        expect(sut.refusal).to be_nil
      end
    end

    context 'when the other local is reached by another path' do
      let(:alias_path) { '/fixture/alias/CLAUDE.local.local.md' }
      let(:input) { call_tool('Write', 'file_path' => alias_path) }

      before { stub(File).realpath(alias_path) { own } }

      it 'allows the write' do
        expect(sut.refusal).to be_nil
      end
    end

    context 'when the other local does not exist yet' do
      before do
        stub(File).exist?(other) { false }
        stub(File).realpath('/fixture/kent') { '/fixture/kent' }
      end

      it 'refuses the write' do
        expect(sut.refusal).to eq(blocked)
      end
    end

    context 'when the other local dir is missing' do
      before do
        stub(File).exist?(other) { false }
        stub(File).realpath('/fixture/kent') { raise Errno::ENOENT }
      end

      it 'refuses the write' do
        expect(sut.refusal).to eq(blocked)
      end
    end

    context 'when the tool is Edit' do
      let(:input) { call_tool('Edit', 'file_path' => other) }

      it 'refuses the edit' do
        expect(sut.refusal).to eq(blocked)
      end
    end

    context 'when the tool is NotebookEdit' do
      let(:input) { call_tool('NotebookEdit', 'notebook_path' => other) }

      it 'refuses the edit' do
        expect(sut.refusal).to eq(blocked)
      end
    end

    context 'when the file is not a local' do
      let(:input) { call_tool('Write', 'file_path' => '/fixture/a.md') }

      it 'allows the write' do
        expect(sut.refusal).to be_nil
      end
    end

    context 'when the tool only reads' do
      let(:input) { call_tool('Read', 'file_path' => other) }

      it 'allows the read' do
        expect(sut.refusal).to be_nil
      end
    end

    context 'when a bash command reads another local' do
      let(:input) { bash("cat #{other} 2>&1") }

      it 'allows the read' do
        expect(sut.refusal).to be_nil
      end
    end

    context 'when a bash command writes another local' do
      let(:input) { bash("echo hi > #{other}") }

      it 'refuses the write' do
        expect(sut.refusal).to eq(blocked)
      end
    end

    context 'when a bash command edits another local with sed' do
      let(:input) { bash("sed -i 's/a/b/' #{other}") }

      it 'refuses the write' do
        expect(sut.refusal).to eq(blocked)
      end
    end

    context 'when a bash command runs ruby over another local' do
      let(:input) { bash("ruby -e 'x' #{other}") }

      it 'refuses the write' do
        expect(sut.refusal).to eq(blocked)
      end
    end

    context 'when a bash command writes its own local' do
      let(:input) { bash("tee #{own}") }

      it 'allows the write' do
        expect(sut.refusal).to be_nil
      end
    end

    context 'when a bash command has no local in it' do
      let(:input) { bash('echo hi > /tmp/x') }

      it 'allows the write' do
        expect(sut.refusal).to be_nil
      end
    end
  end
end
