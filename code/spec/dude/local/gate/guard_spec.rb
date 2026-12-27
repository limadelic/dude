require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/guard'
require 'tmpdir'
require 'etc'

describe Dude::Local::Gate::Guard do
  include RR::DSL

  let(:sut) { described_class.new(input, claude) }
  let(:claude) { '/fixture/.claude' }
  let(:cwd) { '/fixture/silo' }
  let(:own) { '/fixture/silo/CLAUDE.local.local.md' }
  let(:other) { '/fixture/kent/CLAUDE.local.md' }
  let(:input) { call_tool('Write', 'file_path' => other) }

  def call_tool(tool_name, tool_input)
    { 'cwd' => cwd, 'tool_name' => tool_name, 'tool_input' => tool_input }
  end

  def bash(command)
    call_tool('Bash', 'command' => command)
  end

  def blocked(target)
    "Blocked: you can only write your own local: #{own}. " \
      "Send the line to the dude that owns #{target}."
  end

  describe '#refusal' do
    context 'with the files stubbed' do
      let(:resolver) { Object.new }

      before do
        stub(Dude::Local::Resolver).new(input, claude) { resolver }
        stub(resolver).path { own }
        stub(File).exist?(anything) { true }
        stub(File).realpath(anything) { |path| path }
        stub(Dir).home { '/fixture' }
      end

      context 'when a tool writes another local' do
        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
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
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when the other local dir is missing' do
        before do
          stub(File).exist?(other) { false }
          stub(File).realpath('/fixture/kent') { raise Errno::ENOENT }
        end

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when no own local resolves' do
        before { stub(resolver).path { nil } }

        it 'refuses the write as unresolved' do
          expect(sut.refusal)
            .to eq(
              'Blocked: no local resolved for this session. ' \
                "Send the line to the dude that owns #{other}."
            )
        end
      end

      context 'when the tool is Edit' do
        let(:input) { call_tool('Edit', 'file_path' => other) }

        it 'refuses the edit' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when the tool is NotebookEdit' do
        let(:input) { call_tool('NotebookEdit', 'notebook_path' => other) }

        it 'refuses the edit' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a tool writes another fork local' do
        let(:fork_local) { '/fixture/kent/CLAUDE.local.zim.md' }
        let(:input) { call_tool('Write', 'file_path' => fork_local) }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(fork_local))
        end
      end

      context 'when the tool input has a file path that is not a string' do
        let(:input) { call_tool('Write', 'file_path' => 5) }

        it 'allows the write' do
          expect(sut.refusal).to be_nil
        end
      end

      context 'when the tool input is an integer' do
        let(:input) { call_tool('Write', 5) }

        it 'allows the write' do
          expect(sut.refusal).to be_nil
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

      context 'when the tool input is not an object' do
        let(:input) { call_tool('Bash', 'nope') }

        it 'allows the call' do
          expect(sut.refusal).to be_nil
        end
      end

      context 'when a bash command writes another local with >' do
        let(:input) { bash("echo hi > #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command writes another local with >>' do
        let(:input) { bash("echo hi >> #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command writes another local with 2>' do
        let(:input) { bash("ls 2> #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command writes another local with &>' do
        let(:input) { bash("ls &> #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command writes another local with tee' do
        let(:input) { bash("echo hi | tee #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command runs exec on tee into another local' do
        let(:input) { bash("exec tee #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command runs time on tee into another local' do
        let(:input) { bash("time tee #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command moves onto another local' do
        let(:input) { bash("mv /tmp/x #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command copies onto another local' do
        let(:input) { bash("cp /tmp/x #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command edits another local with sed' do
        let(:input) { bash("sed -i 's/a/b/' #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command runs ruby over another local' do
        let(:input) { bash("ruby -e 'x' #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command runs node over another local' do
        let(:input) { bash("node -e 'x' #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      [
        "perl -i -pe 's/a/b/' /fixture/kent/CLAUDE.local.md",
        "awk -i inplace '{ print }' /fixture/kent/CLAUDE.local.md",
        "dd if=/tmp/x of=/fixture/kent/CLAUDE.local.md",
        "truncate -s 0 /fixture/kent/CLAUDE.local.md",
        "python3 edit.py /fixture/kent/CLAUDE.local.md"
      ].each do |command|
        context "when a bash command is #{command}" do
          let(:input) { bash(command) }

          it 'refuses the write' do
            expect(sut.refusal).to eq(blocked(other))
          end
        end
      end

      kent = '/fixture/kent/CLAUDE.local.md'
      [
        %(ruby -e "File.write('#{kent}','x')"),
        %(node -e "require('fs').writeFileSync('#{kent}')"),
        %(python3 -c "open('#{kent}','w').write('x')")
      ].each do |command|
        context "when a script writes another local in its text: #{command}" do
          let(:input) { bash(command) }

          it 'refuses the write' do
            expect(sut.refusal).to eq(blocked(other))
          end
        end
      end

      context 'when a script writes a relative local in its text' do
        let(:input) { bash(%(ruby -e "File.write('CLAUDE.local.md','x')")) }

        it 'refuses the write to the local under cwd' do
          expect(sut.refusal).to eq(blocked('/fixture/silo/CLAUDE.local.md'))
        end
      end

      context 'when a script reads its own local' do
        let(:input) do
          bash(%(ruby -e "puts File.read('#{own}')"))
        end

        it 'allows the read' do
          expect(sut.refusal).to be_nil
        end
      end

      context 'when a bash command writes a relative local' do
        let(:input) { bash('echo hi > CLAUDE.local.md') }

        it 'refuses the write to the local under cwd' do
          expect(sut.refusal).to eq(blocked('/fixture/silo/CLAUDE.local.md'))
        end
      end

      context 'when a bash command writes a local under $HOME' do
        let(:input) { bash('echo hi > $HOME/kent/CLAUDE.local.md') }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command writes a local under ~' do
        let(:input) { bash('echo hi > ~/kent/CLAUDE.local.md') }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when an escaped quote hides a redirect' do
        let(:input) { bash("echo \\'x > #{other}; echo \\'") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when an escaped double quote hides a redirect' do
        let(:input) { bash("echo \\\"x > #{other}; echo \\\"") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command writes a local under ~user' do
        let(:user) { Etc.getpwuid.name }
        let(:input) { bash("echo hi > ~#{user}/kent/CLAUDE.local.md") }
        let(:expanded) { File.expand_path("~#{user}/kent/CLAUDE.local.md") }

        it 'refuses the write to the expanded path' do
          expect(sut.refusal).to eq(blocked(expanded))
        end
      end

      context 'when a local target names a missing user' do
        let(:input) { bash('echo hi > ~nosuchuser/CLAUDE.local.md') }

        it 'refuses the write as unresolved' do
          expect(sut.refusal).to match(/\ABlocked: cannot resolve your local: /)
        end
      end

      context 'when a non-local target names a missing user' do
        let(:input) { bash('echo hi > ~nosuchuser/x.md') }

        it 'allows the write' do
          expect(sut.refusal).to be_nil
        end
      end

      context 'when the resolver raises for a local target' do
        let(:unresolved) { 'Blocked: cannot resolve your local: bad row' }

        before { stub(resolver).path { raise ArgumentError, 'bad row' } }

        it 'refuses the write as unresolved' do
          expect(sut.refusal).to eq(unresolved)
        end
      end

      context 'when a bash command writes another local after a newline' do
        let(:input) { bash("echo ok\ntee #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command writes another local after a single &' do
        let(:input) { bash("echo ok & tee #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      [
        'echo hi >| /fixture/kent/CLAUDE.local.md',
        'echo hi>/fixture/kent/CLAUDE.local.md',
        "bash -c 'echo hi > /fixture/kent/CLAUDE.local.md'",
        "sh -c 'echo hi | tee /fixture/kent/CLAUDE.local.md'",
        "bash -lc 'echo hi > /fixture/kent/CLAUDE.local.md'",
        "sh -xc 'echo hi | tee /fixture/kent/CLAUDE.local.md'",
        "zsh -ec 'cp /tmp/x /fixture/kent/CLAUDE.local.md'",
        '(cp /tmp/x /fixture/kent/CLAUDE.local.md)',
        'echo a | { tee /fixture/kent/CLAUDE.local.md; }',
        'echo $(tee /fixture/kent/CLAUDE.local.md)',
        'echo `tee /fixture/kent/CLAUDE.local.md`',
        'cp -t /fixture/kent /tmp/CLAUDE.local.md',
        'cp --target-directory=/fixture/kent /tmp/CLAUDE.local.md'
      ].each do |command|
        context "when a bash command is #{command}" do
          let(:input) { bash(command) }

          it 'refuses the write' do
            expect(sut.refusal).to eq(blocked(other))
          end
        end
      end

      context 'when cp -t copies a file with another name into the dir' do
        let(:input) { bash('cp -t /fixture/kent /tmp/notes.md') }

        it 'lets the write pass' do
          expect(sut.refusal).to be_nil
        end
      end

      context 'when a bash command greps a quoted > next to another local' do
        let(:input) { bash("grep '>' #{other}") }

        it 'allows the read' do
          expect(sut.refusal).to be_nil
        end
      end

      context 'when a bash command has an unbalanced quote next to a local' do
        let(:input) { bash("echo 'x > #{other}") }

        it 'refuses the write as unresolved' do
          expect(sut.refusal).to match(/\ABlocked: cannot resolve your local: /)
        end
      end

      context 'when a bash command has an unbalanced quote with no local' do
        let(:input) { bash("echo 'x > /tmp/x") }

        it 'allows the write' do
          expect(sut.refusal).to be_nil
        end
      end

      context 'when a bash command moves another local away' do
        let(:input) { bash("mv #{other} /tmp/x") }

        it 'refuses the move' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command writes another local with ${HOME}' do
        let(:input) { bash('echo hi > ${HOME}/kent/CLAUDE.local.md') }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
        end
      end

      context 'when a bash command runs tee by its full path' do
        let(:input) { bash("echo hi | /usr/bin/tee #{other}") }

        it 'refuses the write' do
          expect(sut.refusal).to eq(blocked(other))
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

      [
        %(echo "$(tee /fixture/kent/CLAUDE.local.md)"),
        %(echo "$(printf x > /fixture/kent/CLAUDE.local.md)"),
        %(echo "$(echo $(tee /fixture/kent/CLAUDE.local.md))"),
        %(x=$(tee /fixture/kent/CLAUDE.local.md)),
        %(FOO=$(tee /fixture/kent/CLAUDE.local.md) true),
        %(echo x$(tee /fixture/kent/CLAUDE.local.md)),
        %(echo "a" "`tee /fixture/kent/CLAUDE.local.md`"),
        %(echo hi > >(tee /fixture/kent/CLAUDE.local.md)),
        %(echo ${x:-$(tee /fixture/kent/CLAUDE.local.md)}),
        %(echo "${x:-$(tee /fixture/kent/CLAUDE.local.md)}"),
        %(FOO=1 tee /fixture/kent/CLAUDE.local.md)
      ].each do |command|
        context "when a bash substitution writes another local: #{command}" do
          let(:input) { bash(command) }

          it 'refuses the write' do
            expect(sut.refusal).to eq(blocked(other))
          end
        end
      end

      [
        'command tee /fixture/kent/CLAUDE.local.md',
        'env FOO=1 tee /fixture/kent/CLAUDE.local.md',
        'nohup tee /fixture/kent/CLAUDE.local.md',
        'echo hi | sudo tee /fixture/kent/CLAUDE.local.md',
        %(eval "tee /fixture/kent/CLAUDE.local.md"),
        'xargs tee /fixture/kent/CLAUDE.local.md'
      ].each do |command|
        context "when a bash command wraps a write: #{command}" do
          let(:input) { bash(command) }

          it 'refuses the write' do
            expect(sut.refusal).to eq(blocked(other))
          end
        end
      end

      [
        %(grep '>' /fixture/kent/CLAUDE.local.md),
        %[grep "(" /fixture/kent/CLAUDE.local.md],
        %(cp /fixture/kent/CLAUDE.local.md /tmp/x),
        %(cat /fixture/kent/CLAUDE.local.md),
        %(echo '$(tee /fixture/kent/CLAUDE.local.md)')
      ].each do |command|
        context "when a bash command only reads another local: #{command}" do
          let(:input) { bash(command) }

          it 'allows the read' do
            expect(sut.refusal).to be_nil
          end
        end
      end

      [
        "cat /fixture/kent/CLAUDE.local.md > /tmp/x",
        "cat /fixture/kent/CLAUDE.local.md && echo ok > /tmp/y",
        "cat /fixture/kent/CLAUDE.local.md 2>&1",
        "grep -n mv /fixture/kent/CLAUDE.local.md",
        "grep tee /fixture/kent/CLAUDE.local.md",
        "cp /fixture/kent/CLAUDE.local.md /tmp/x"
      ].each do |command|
        context "when a bash command only reads another local: #{command}" do
          let(:input) { bash(command) }

          it 'allows the read' do
            expect(sut.refusal).to be_nil
          end
        end
      end
    end

    context 'with a symlinked home' do
      it 'allows its own local reached through the link' do
        Dir.mktmpdir do |dir|
          home = File.join(dir, 'home')
          link = File.join(dir, 'link')
          Dir.mkdir(home)
          File.symlink(home, link)
          target = File.join(link, 'CLAUDE.local.md')
          data = call_tool('Write', 'file_path' => target).merge('cwd' => link)
          guard = described_class.new(data, File.join(dir, '.claude'))

          expect(guard.refusal).to be_nil
        end
      end
    end
  end
end
