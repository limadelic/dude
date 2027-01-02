require_relative '../../../spec_helper'
require 'dude/local/gate/guard'

module Dude
  module Local
    module Gate
      describe Guard do
        kent = '/fixture/kent/CLAUDE.local.md'
        silo_list = [
          'echo hi > CLAUDE.local.md',
          %(ruby -e "File.write('CLAUDE.local.md','x')")
        ]
        home_list = [
          'echo hi > $HOME/kent/CLAUDE.local.md',
          'echo hi > ~/kent/CLAUDE.local.md',
          'echo hi > ${HOME}/kent/CLAUDE.local.md',
          'echo hi | /usr/bin/tee /fixture/kent/CLAUDE.local.md',
          "echo ok\ntee /fixture/kent/CLAUDE.local.md",
          'echo ok & tee /fixture/kent/CLAUDE.local.md',
          "echo \\'x > /fixture/kent/CLAUDE.local.md; echo \\'",
          "echo \\\"x > /fixture/kent/CLAUDE.local.md; echo \\\"",
          'mv /fixture/kent/CLAUDE.local.md /tmp/x'
        ]
        writers_list = [
          'echo hi > /fixture/kent/CLAUDE.local.md',
          'echo hi >> /fixture/kent/CLAUDE.local.md',
          'ls 2> /fixture/kent/CLAUDE.local.md',
          'ls &> /fixture/kent/CLAUDE.local.md',
          'echo hi | tee /fixture/kent/CLAUDE.local.md',
          'exec tee /fixture/kent/CLAUDE.local.md',
          'time tee /fixture/kent/CLAUDE.local.md',
          'mv /tmp/x /fixture/kent/CLAUDE.local.md',
          'cp /tmp/x /fixture/kent/CLAUDE.local.md',
          'uniq /tmp/x /fixture/kent/CLAUDE.local.md',
          "sed -i 's/a/b/' /fixture/kent/CLAUDE.local.md",
          "ruby -e 'x' /fixture/kent/CLAUDE.local.md",
          "node -e 'x' /fixture/kent/CLAUDE.local.md",
          "frob -i -pe 's/a/b/' /fixture/kent/CLAUDE.local.md",
          "awk -i inplace '{ print }' /fixture/kent/CLAUDE.local.md",
          'dd if=/tmp/x of=/fixture/kent/CLAUDE.local.md',
          'truncate -s 0 /fixture/kent/CLAUDE.local.md',
          'frob edit.rb /fixture/kent/CLAUDE.local.md',
          'ruby -i -pe \'x\' /fixture/kent/CLAUDE.local.md',
          'ed /fixture/kent/CLAUDE.local.md',
          'touch /fixture/kent/CLAUDE.local.md',
          'rsync /tmp/x /fixture/kent/CLAUDE.local.md',
          'bash edit.sh /fixture/kent/CLAUDE.local.md',
          'if true; then frob /fixture/kent/CLAUDE.local.md; fi',
          'for x in 1; do frob /fixture/kent/CLAUDE.local.md; done',
          'git checkout -- /fixture/kent/CLAUDE.local.md',
          'git restore /fixture/kent/CLAUDE.local.md',
          'git rm /fixture/kent/CLAUDE.local.md',
          'git -C /fixture checkout -- /fixture/kent/CLAUDE.local.md',
          'git diff --output=/fixture/kent/CLAUDE.local.md',
          'git diff --output /fixture/kent/CLAUDE.local.md',
          'git log --output=/fixture/kent/CLAUDE.local.md',
          'git show --output /fixture/kent/CLAUDE.local.md',
          'find /fixture/kent/CLAUDE.local.md -delete',
          'find /tmp -fprint /fixture/kent/CLAUDE.local.md',
          'find /fixture/kent/CLAUDE.local.md -exec tee {} +',
          'xxd -r /tmp/x /fixture/kent/CLAUDE.local.md',
          "cat > /fixture/kent/CLAUDE.local.md <<EOF\nsee\nEOF",
          "cat <<EOF\nok\nEOF\ntee /fixture/kent/CLAUDE.local.md",
          "bash <<EOF\ntee /fixture/kent/CLAUDE.local.md\nEOF",
          "cat <<EOF\n$(tee /fixture/kent/CLAUDE.local.md)\nEOF",
          "cat <<EOF | sh\ntee /fixture/kent/CLAUDE.local.md\nEOF",
          'find /fixture/kent/CLAUDE.local.md -exec bash -c x {} +',
          'sort -o /fixture/kent/CLAUDE.local.md /tmp/x',
          'sort -o/fixture/kent/CLAUDE.local.md /tmp/x',
          'sort --output=/fixture/kent/CLAUDE.local.md /tmp/x',
          "ssh host <<EOF\ntee /fixture/kent/CLAUDE.local.md\nEOF",
          %(echo "<<EOF"\ntee /fixture/kent/CLAUDE.local.md),
          "echo $((1<<2))\ntee /fixture/kent/CLAUDE.local.md",
          "tee #{kent} <<EOF\nx\nEOF",
          "/bin/bash <<EOF\ntee #{kent}\nEOF",
          "bash -x <<EOF\ntee #{kent}\nEOF",
          "sudo bash <<EOF\ntee #{kent}\nEOF",
          "env X=1 sh <<EOF\ntee #{kent}\nEOF",
          "cat <<EOF | /bin/sh\ntee #{kent}\nEOF",
          "cd x && bash -s <<EOF\ntee #{kent}\nEOF",
          "cat <<'EOF' | bash\ntee #{kent}\nEOF",
          "ls # it's\ntee #{kent}\nls # x'",
          'sort /tmp/x -o /fixture/kent/CLAUDE.local.md',
          'sort /tmp/x --output /fixture/kent/CLAUDE.local.md',
          'sort /tmp/x -o/fixture/kent/CLAUDE.local.md',
          "sudo -u x bash <<EOF\ntee #{kent}\nEOF",
          "env -i bash <<EOF\ntee #{kent}\nEOF",
          "cat <<EOF | sudo bash\ntee #{kent}\nEOF",
          "cat <<EOF | ssh host\ntee #{kent}\nEOF",
          "cat > /tmp/run.sh <<EOF && bash /tmp/run.sh\ntee #{kent}\nEOF",
          "cat <<EOF |bash\ntee #{kent}\nEOF",
          "cat <<EOF|bash\ntee #{kent}\nEOF",
          "ruby <<'EOF'\nFile.write('#{kent}', 'x')\nEOF",
          "dash <<'EOF'\ntee #{kent}\nEOF",
          "ksh <<'EOF'\ntee #{kent}\nEOF",
          "source /dev/stdin <<'EOF'\ntee #{kent}\nEOF",
          ". /dev/stdin <<'EOF'\ntee #{kent}\nEOF"
        ]
        script_list = [
          %(ruby -e "File.write('#{kent}','x')"),
          %(node -e "require('fs').writeFileSync('#{kent}')"),
          %(frob -c "open('#{kent}','w').write('x')")
        ]
        wrapped_list = [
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
          'cp --target-directory=/fixture/kent /tmp/CLAUDE.local.md',
          'command tee /fixture/kent/CLAUDE.local.md',
          'env FOO=1 tee /fixture/kent/CLAUDE.local.md',
          'nohup tee /fixture/kent/CLAUDE.local.md',
          'echo hi | sudo tee /fixture/kent/CLAUDE.local.md',
          %(eval "tee /fixture/kent/CLAUDE.local.md"),
          'xargs tee /fixture/kent/CLAUDE.local.md',
          "bash -c 'echo hi > /fixture/kent/CLAUDE.local.md' dude",
          "bash -c \"$(cat <<'EOF'\ntee #{kent}\nEOF\n)\"",
          "eval \"$(cat <<'EOF'\ntee #{kent}\nEOF\n)\""
        ]
        substitution_list = [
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
        ]
        cannot_list = [
          'echo hi > ~nosuchuser/CLAUDE.local.md',
          "echo 'x > /fixture/kent/CLAUDE.local.md"
        ]
        allowed_list = [
          'echo hi > ~nosuchuser/x.md',
          "echo 'x > /tmp/x",
          'cp -t /fixture/kent /tmp/notes.md',
          "grep '>' /fixture/kent/CLAUDE.local.md",
          "tee /fixture/silo/CLAUDE.local.local.md",
          "echo 'x>/fixture/kent/CLAUDE.local.md'",
          "sed 's/a/b/' /fixture/kent/CLAUDE.local.md",
          'echo hi > /tmp/x',
          "ruby -e \"puts File.read('/fixture/silo/CLAUDE.local.local.md')\"",
          'head -3 /fixture/kent/CLAUDE.local.md',
          'wc -c /fixture/kent/CLAUDE.local.md',
          "git commit -m 'cut /fixture/kent/CLAUDE.local.md'",
          'dude kent read /fixture/kent/CLAUDE.local.md',
          "for f in #{kent}; do cat #{kent}; done",
          'if grep -q x /fixture/kent/CLAUDE.local.md; then echo ok; fi',
          'pbcopy < /fixture/kent/CLAUDE.local.md',
          'find /fixture -name CLAUDE.local.md',
          'git diff /fixture/kent/CLAUDE.local.md',
          'git log -- /fixture/kent/CLAUDE.local.md',
          'git show HEAD:/fixture/kent/CLAUDE.local.md',
          'git add /fixture/kent/CLAUDE.local.md',
          'git -C /fixture status /fixture/kent/CLAUDE.local.md',
          'find /fixture/kent/CLAUDE.local.md -type f',
          '# read /fixture/kent/CLAUDE.local.md',
          'ls # /fixture/kent/CLAUDE.local.md',
          'cp /tmp/x # /fixture/kent/CLAUDE.local.md',
          "cat > /tmp/x <<EOF\nsee /fixture/kent/CLAUDE.local.md\nEOF",
          "cat <<'EOF'\ntee /fixture/kent/CLAUDE.local.md\nEOF",
          %(cat <<"EOF"\ntee /fixture/kent/CLAUDE.local.md\nEOF),
          "cat <<-EOF\n\tsee /fixture/kent/CLAUDE.local.md\n\tEOF",
          "cat <<'EOF'\n$(tee /fixture/kent/CLAUDE.local.md)\nEOF",
          'find . -name CLAUDE.local.md -exec grep -l x {} +',
          'find /fixture/kent/CLAUDE.local.md -exec cat {} +',
          'sort /fixture/kent/CLAUDE.local.md',
          'git ls-tree HEAD /fixture/kent/CLAUDE.local.md',
          "gh pr create --body-file - <<'EOF'\ntee #{kent}\nEOF",
          "git commit -F - <<'EOF'\ntee #{kent}\nEOF",
          "cd x && cat > /tmp/x <<'EOF'\ntee #{kent}\nEOF",
          "cat > /tmp/run.sh <<'EOF'\ntee #{kent}\nEOF",
          "ls # don't touch #{kent}",
          "sort #{kent} -o /tmp/x",
          "sort -o /tmp/x #{kent}",
          "sort /tmp/x --output /tmp/y #{kent}",
          "git commit -m \"$(cat <<'EOF'\ntee #{kent}\nEOF\n)\"",
          'git diff --output=/tmp/x /fixture/kent/CLAUDE.local.md'
        ]
        refused_list = home_list + writers_list + script_list + wrapped_list
        reads_list = [
          %(grep '>' /fixture/kent/CLAUDE.local.md),
          %[grep "(" /fixture/kent/CLAUDE.local.md],
          %(cp /fixture/kent/CLAUDE.local.md /tmp/x),
          %(cat /fixture/kent/CLAUDE.local.md),
          %(echo '$(tee /fixture/kent/CLAUDE.local.md)'),
          'jq . /fixture/kent/CLAUDE.local.md',
          'bat /fixture/kent/CLAUDE.local.md'
        ]
        output_list = [
          'cat /fixture/kent/CLAUDE.local.md > /tmp/x',
          'cat /fixture/kent/CLAUDE.local.md && echo ok > /tmp/y',
          'cat /fixture/kent/CLAUDE.local.md 2>&1',
          'grep -n mv /fixture/kent/CLAUDE.local.md',
          'grep tee /fixture/kent/CLAUDE.local.md',
          'cp /fixture/kent/CLAUDE.local.md /tmp/x'
        ]

        let(:claude) { '/fixture/.claude' }
        let(:resolver) { Object.new }
        let(:own) { '/fixture/silo/CLAUDE.local.local.md' }
        let(:other) { kent }
        let(:zim) { '/fixture/kent/CLAUDE.local.zim.md' }
        let(:link) { '/fixture/link/CLAUDE.local.md' }
        let(:tilde_path) { '~ghost/kent/CLAUDE.local.md' }
        let(:tilde_user) { "echo hi > #{tilde_path}" }
        let(:expanded) { '/fixture/ghost/kent/CLAUDE.local.md' }
        let(:blocked) do
          'Blocked: you can only write your own local: ' \
      '/fixture/silo/CLAUDE.local.local.md. Send the line to the dude that ' \
      'owns /fixture/kent/CLAUDE.local.md.'
        end
        let(:blocked_zim) do
          'Blocked: you can only write your own local: ' \
      '/fixture/silo/CLAUDE.local.local.md. Send the line to the dude that ' \
      'owns /fixture/kent/CLAUDE.local.zim.md.'
        end
        let(:blocked_silo) do
          'Blocked: you can only write your own local: ' \
      '/fixture/silo/CLAUDE.local.local.md. Send the line to the dude that ' \
      'owns /fixture/silo/CLAUDE.local.md.'
        end
        let(:blocked_user) do
          'Blocked: you can only write your own local: ' \
      '/fixture/silo/CLAUDE.local.local.md. Send the line to the dude that ' \
      "owns #{expanded}."
        end
        let(:unresolved) do
          'Blocked: no local resolved for this session. Send the line to the ' \
      'dude that owns /fixture/kent/CLAUDE.local.md.'
        end
        let(:bad_row) { 'Blocked: cannot resolve your local: bad row' }
        let(:cannot) { /\ABlocked: cannot resolve your local: / }

        before do
          stub(resolver).path { own }
          stub(Files).exist?(is_a(String)) { true }
          stub(Files).directory?(is_a(String)) { false }
          stub(Files).realpath(is_a(String)) { |path| path }
          stub(Env).home { '/fixture' }
        end

        def run_tool(tool_name, tool_input)
          input = {
            'cwd' => '/fixture/silo', 'tool_name' => tool_name,
            'tool_input' => tool_input
          }
          stub(Resolver).new(input, claude) { resolver }
          described_class.new(input, claude).refusal
        end

        def write(path) = run_tool('Write', 'file_path' => path)

        def edit(path) = run_tool('Edit', 'file_path' => path)

        def multi(path) = run_tool('MultiEdit', 'file_path' => path)

        def read(path) = run_tool('Read', 'file_path' => path)

        def notebook(path) = run_tool('NotebookEdit', 'notebook_path' => path)

        def bash(command) = run_tool('Bash', 'command' => command)

        describe '#refusal' do
          it('refuses another local') { expect(write(other)).to eq(blocked) }
          it('allows its own local') { expect(write(own)).to be_nil }
          it('refuses an Edit') { expect(edit(other)).to eq(blocked) }
          it('refuses a MultiEdit') { expect(multi(other)).to eq(blocked) }
          it('refuses a NotebookEdit') do
            expect(notebook(other)).to eq(blocked)
          end
          it('refuses a fork local') { expect(write(zim)).to eq(blocked_zim) }
          it('allows a non-string path') { expect(write(5)).to be_nil }
          it('allows an integer input') do
            expect(run_tool('Write', 5)).to be_nil
          end
          context 'when the file is not a local' do
            before { dont_allow(resolver).path }

            it('allows the write') { expect(write('/a.md')).to be_nil }
          end
          it('allows a Read of another local') { expect(read(other)).to be_nil }
          it('allows a string input') do
            expect(run_tool('Bash', 'nope')).to be_nil
          end
          context 'with a ~user path' do
            before do
              stub(File).expand_path(tilde_path, '/fixture/silo') { expanded }
            end

            it('refuses ~user') { expect(bash(tilde_user)).to eq(blocked_user) }
          end
          context 'when another path reaches its own local' do
            let(:alias_path) { '/fixture/alias/CLAUDE.local.local.md' }

            before { stub(Files).realpath(alias_path) { own } }

            it('allows the write') { expect(write(alias_path)).to be_nil }
          end

          context 'with a symlinked home' do
            before { stub(Files).realpath(link) { own } }

            it('allows its own link') { expect(write(link)).to be_nil }
          end

          context 'when the other local does not exist yet' do
            before do
              stub(Files).exist?(other) { false }
              stub(Files).directory?('/fixture/kent') { true }
            end

            it('refuses the write') { expect(write(other)).to eq(blocked) }
          end

          context 'when the other local dir is missing' do
            before { stub(Files).exist?(other) { false } }

            it('refuses the write') { expect(write(other)).to eq(blocked) }
          end

          context 'when no own local resolves' do
            before { stub(resolver).path { nil } }

            it('refuses as unresolved') do
              expect(write(other)).to eq(unresolved)
            end
          end

          context 'when the resolver raises for a local target' do
            before { stub(resolver).path { raise ArgumentError, 'bad row' } }

            it('refuses as unresolved') { expect(write(other)).to eq(bad_row) }
          end

          silo_list.each do |command|
            it("refuses #{command}") do
              expect(bash(command)).to eq(blocked_silo)
            end
          end

          refused_list.each do |command|
            it("refuses #{command}") { expect(bash(command)).to eq(blocked) }
          end

          substitution_list.each do |command|
            it("refuses #{command}") { expect(bash(command)).to eq(blocked) }
          end

          cannot_list.each do |command|
            it("refuses #{command}") { expect(bash(command)).to match(cannot) }
          end

          allowed_list.each do |command|
            it("allows #{command}") { expect(bash(command)).to be_nil }
          end

          reads_list.each do |command|
            it("allows a read #{command}") { expect(bash(command)).to be_nil }
          end

          output_list.each do |command|
            it("allows #{command}") { expect(bash(command)).to be_nil }
          end
        end
      end
    end
  end
end
