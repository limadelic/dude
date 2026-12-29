require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/rename'

module Dude
  module Dudes
    module Moves
      module Relocate
        describe Rename do
          let(:sut) { described_class.new(home, names, shared) }
          let(:shared) { false }
          let(:home) { '/fixture/fig/.claude/silos/otter' }
          let(:target) { '/fixture/fig/.claude/silos/wren' }
          let(:names) do
            {
              'fig.otter' => 'fig.wren',
              'fig.otter ⑂ dew' => 'fig.wren ⑂ dew',
              'fig.otter ⑂ ox' => 'fig.wren ⑂ ox'
            }
          end
          let(:locale) { Encoding.find('UTF-8') }
          let(:aliases) { {} }
          let(:disk) { { agent_old => agent, locals_path => locals } }
          let(:written) do
            sut.call
            disk
          end
          let(:agent_old) { "#{home}/.claude/agents/otter.md" }
          let(:agent_new) { "#{home}/.claude/agents/wren.md" }
          let(:full_new) { "#{home}/.claude/agents/fig.wren.md" }
          let(:agent_keys) { written.keys.grep(/agents/) }
          let(:agent) { "---\nname: otter\ndescription: x\n---\nname: otter\n" }
          let(:agent_want) do
            "---\nname: wren\ndescription: x\n---\nname: otter\n"
          end
          let(:agent_out) { written[agent_new] }
          let(:locals_path) { "#{home}/CLAUDE.local.md" }
          let(:locals) do
            "# Locals\n\n- fig.otter ⑂ dew: #{home}/dew.md\n" \
      "- fig.otter ⑂ ox: #{home}x/dew.md\n- plum: /fixture/plum.md\n" \
      "\n# Notes\n- fig.otter: #{home}/x.md\n"
          end
          let(:locals_want) do
            "# Locals\n\n- fig.wren ⑂ dew: #{target}/dew.md\n" \
      "- fig.wren ⑂ ox: #{home}x/dew.md\n- plum: /fixture/plum.md\n" \
      "\n# Notes\n- fig.otter: #{home}/x.md\n"
          end
          let(:locals_out) { written[locals_path] }

          before { store(Files) }

          def store(fs)
            stub(fs).exist? { |path| disk.key?(path) }
            stub(fs).read { |path, opts = {}| decode(path, opts) }
            stub(fs).write { |path, text| disk[path] = text }
            links(fs)
          end

          def links(fs)
            stub(fs).rename { |from, to| disk[to] = disk.delete(from) }
            stub(fs).identical? do |dir, folder|
              aliases.fetch(dir, dir) == folder
            end
          end

          def decode(path, opts)
            disk.fetch(path) { raise Files::Gone }.dup.force_encoding(
              opts.fetch(:encoding, locale)
            )
          end

          describe 'homes' do
            it('moves the folder') { expect(sut.homes).to eq(home => target) }

            context 'with the full old name' do
              let(:home) { '/fixture/fig/.claude/silos/fig.otter' }
              let(:target) { '/fixture/fig/.claude/silos/fig.wren' }

              it('moves to full new name') do
                expect(sut.homes).to eq(home => target)
              end
            end

            context 'under a parent that is not silos' do
              let(:home) { '/fixture/fig/otter' }

              it('does not move') { expect(sut.homes).to eq({}) }
            end

            context 'under dudes with another name' do
              let(:home) { '/fixture/fig/.claude/silos/plum' }

              it('does not move') { expect(sut.homes).to eq({}) }
            end

            context 'when the name stays the same' do
              let(:names) { { 'otter' => 'otter' } }

              it('does not move') { expect(sut.homes).to eq({}) }
            end

            context 'under dudes with a new name' do
              let(:home) { '/fixture/x/.claude/dudes/otter' }
              let(:target) { '/fixture/x/.claude/dudes/fox' }
              let(:names) { { 'otter' => 'fox' } }

              it('moves to the new name') do
                expect(sut.homes).to eq(home => target)
              end
            end

            context 'when the home is shared with another dude' do
              let(:shared) { true }

              it('does not move') { expect(sut.homes).to eq({}) }
            end
          end

          describe 'agents' do
            let(:full) { { 'fig.otter' => 'fig.wren' } }
            let(:both) { { 'otter' => 'wren', 'fig.otter' => 'fig.wren' } }

            context 'when the home is shared with another dude' do
              let(:shared) { true }

              it('keeps the agent file') { expect(sut.agents).to eq({}) }
            end

            it('maps the last part') do
              expect(sut.agents).to eq('otter' => 'wren')
            end

            context 'with the full name file' do
              let(:disk) { { "#{home}/.claude/agents/fig.otter.md" => agent } }

              it('maps the full name') { expect(sut.agents).to eq(full) }
            end

            context 'with both files' do
              let(:disk) do
                {
                  agent_old => agent,
                  "#{home}/.claude/agents/fig.otter.md" => agent
                }
              end

              it('maps both names') { expect(sut.agents).to eq(both) }
            end

            context 'without an agent file' do
              let(:disk) { {} }

              it('is empty') { expect(sut.agents).to eq({}) }
            end

            context 'under a parent that is not silos' do
              let(:home) { '/fixture/fig/otter' }

              it('is empty') { expect(sut.agents).to eq({}) }
            end
          end

          describe 'call' do
            before { mock(Files).mv(home, target) }

            it('moves the folder') { written }

            it('renames the agent file') do
              expect(agent_keys).to eq([agent_new])
            end

            it('sets the last part') { expect(agent_out).to eq(agent_want) }

            context 'with a name line only in the body of the agent file' do
              let(:agent) { "---\ndescription: x\n---\nname: otter\n" }

              it('keeps the body') { expect(agent_out).to eq(agent) }
            end

            context 'with a name in another frontmatter line' do
              let(:agent) do
                "---\ndescription: a name: x\nname: otter\n---\nbody\n"
              end
              let(:agent_want) do
                "---\ndescription: a name: x\nname: wren\n---\nbody\n"
              end

              it('renames only the name line') do
                expect(agent_out).to eq(agent_want)
              end
            end

            it('renames the Locals rows') do
              expect(locals_out).to eq(locals_want)
            end

            context 'when the Locals heading has two hashes' do
              let(:locals) do
                "## Locals\n\n- fig.otter ⑂ dew: #{home}/dew.md\n"
              end
              let(:locals_want) do
                "## Locals\n\n- fig.wren ⑂ dew: #{target}/dew.md\n"
              end

              it('renames the rows under it') do
                expect(locals_out).to eq(locals_want)
              end
            end

            context 'with a row that reaches the home through a symlink' do
              let(:aliases) { { '/fixture/alias/otter' => home } }
              let(:locals) do
                "# Locals\n\n- fig.otter ⑂ dew: /fixture/alias/otter/dew.md\n"
              end
              let(:locals_want) do
                "# Locals\n\n- fig.wren ⑂ dew: #{target}/dew.md\n"
              end

              it('moves the row path') { expect(locals_out).to eq(locals_want) }
            end

            context 'with a prose row named like a renamed fork' do
              let(:aliases) { { '.' => home } }
              let(:locals) do
                "# Locals\n\n- dew: Get dew working first.\n" \
          "- fig.otter ⑂ dew: #{home}/dew.md\n"
              end
              let(:locals_want) do
                "# Locals\n\n- dew: Get dew working first.\n" \
          "- fig.wren ⑂ dew: #{target}/dew.md\n"
              end

              it('keeps the prose row') do
                expect(locals_out).to eq(locals_want)
              end
            end

            context 'with a row under a symlink that is not the home' do
              let(:locals) do
                "# Locals\n\n- fig.otter ⑂ dew: /fixture/other/dew.md\n"
              end
              let(:locals_want) do
                "# Locals\n\n- fig.wren ⑂ dew: /fixture/other/dew.md\n"
              end

              it('keeps the row path') { expect(locals_out).to eq(locals_want) }
            end

            context 'with a plain rename and a fork renamed under it' do
              let(:names) do
                { 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' }
              end
              let(:locals) do
                "# Locals\n\n- dew: /fixture/dew.md\n" \
          "- otter ⑂ dew: /fixture/dew.md\n- otter: /fixture/otter.md\n"
              end
              let(:locals_want) do
                "# Locals\n\n- dew: /fixture/dew.md\n" \
          "- wren ⑂ dew: /fixture/dew.md\n- wren: /fixture/otter.md\n"
              end

              it('keeps short, renames fork') do
                expect(locals_out).to eq(locals_want)
              end
            end

            context 'with the full name agent file' do
              let(:disk) { { "#{home}/.claude/agents/fig.otter.md" => agent } }

              it('renames to full new name') do
                expect(agent_keys).to eq([full_new])
              end
            end

            context 'without an agent file' do
              let(:disk) { { locals_path => locals } }

              it('writes no agent file') do
                expect(written.keys).to eq([locals_path])
              end
            end

            context 'without a local file' do
              let(:disk) { { agent_old => agent } }

              it('moves the agent only') do
                expect(written.keys).to eq([agent_new])
              end
            end

            context 'with a C locale' do
              let(:locale) { Encoding.find('BINARY') }

              before do
                mock(Files).read(locals_path, encoding: 'UTF-8') { locals }
              end

              it('reads Locals as UTF-8') do
                expect(locals_out).to eq(locals_want)
              end
            end
          end

          describe 'call before the folder moves' do
            before do
              mock(Files).mv(home, target) do
                expect(disk[locals_path]).to eq(locals_want)
              end
            end

            it('renames the Locals first') { written }
          end

          describe 'call without a folder move' do
            before { dont_allow(Files).mv }

            context 'under a parent that is not silos' do
              let(:home) { '/fixture/fig/otter' }
              let(:target) { home }

              it('does not move the folder') { written }

              it('keeps the agent file') do
                expect(written[agent_old]).to eq(agent)
              end

              it('renames rows, keeps paths') do
                expect(locals_out).to eq(locals_want)
              end
            end

            context(
              'with a short fork name and the fork renamed to another fork'
            ) do
              let(:names) { { 'otter ⑂ dew' => 'otter ⑂ fig' } }
              let(:locals) { "# Locals\n\n- dew: /fixture/dew.md\n" }
              let(:locals_want) { "# Locals\n\n- fig: /fixture/dew.md\n" }

              it('renames the short row') do
                expect(locals_out).to eq(locals_want)
              end

              context 'with the full fork row' do
                let(:locals) { "# Locals\n\n- otter ⑂ dew: /fixture/dew.md\n" }
                let(:locals_want) do
                  "# Locals\n\n- otter ⑂ fig: /fixture/dew.md\n"
                end

                it('renames the full row') do
                  expect(locals_out).to eq(locals_want)
                end
              end
            end

            context(
              'with a short fork name and the fork renamed to a plain name'
            ) do
              let(:names) { { 'otter ⑂ dew' => 'plum' } }
              let(:locals) do
                "# Locals\n\n- dew: /fixture/dew.md\n" \
                  "- otter ⑂ dew: /fixture/dew.md\n"
              end
              let(:locals_want) do
                "# Locals\n\n- plum: /fixture/dew.md\n- plum: /fixture/dew.md\n"
              end

              it('renames both rows') { expect(locals_out).to eq(locals_want) }
            end
          end
        end
      end
    end
  end
end
