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
          let(:disk) { { agent_old => agent, locals_path => locals } }
          let(:written) do
            sut.call
            disk
          end
          let(:agent_old) { "#{home}/.claude/agents/otter.md" }
          let(:agent_new) { "#{home}/.claude/agents/wren.md" }
          let(:agent_keys) { written.keys.grep(/agents/) }
          let(:agent) { "---\nname: otter\ndescription: x\n---\nname: otter\n" }
          let(:agent_want) do
            "---\nname: wren\ndescription: x\n---\nname: otter\n"
          end
          let(:agent_out) { written[agent_new] }
          let(:locals_path) { "#{home}/CLAUDE.local.md" }
          let(:locals) do
            "# Locals\n\n- fig.otter ⑂ dew: #{home}/dew.md\n"
          end

          before { store(Files) }

          def store(fs)
            stub(fs).exist? { |path| disk.key?(path) }
            stub(fs).read { |path, opts = {}| decode(path, opts) }
            stub(fs).write { |path, text| disk[path] = text }
            links(fs)
          end

          def links(fs)
            stub(fs).rename { |from, to| disk[to] = disk.delete(from) }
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

            context 'with the full name agent file' do
              let(:disk) { { "#{home}/.claude/agents/fig.otter.md" => agent } }

              it('renames to full new name') do
                expect(agent_keys).to eq(["#{home}/.claude/agents/fig.wren.md"])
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
          end

          describe 'call with a listener' do
            let(:listener) { Roster::Nobody }
            let(:rename) { Object.new }
            let(:heard_target) { target }

            before do
              stub(Files).mv
              stub(Roster::Listener).for(:rename) { listener }
              mock(listener).new(home, heard_target, names) { rename }
              mock(rename).call
            end

            it('tells the listener the new folder') { written }

            context 'when the folder does not move' do
              let(:home) { '/fixture/fig/otter' }
              let(:heard_target) { nil }

              it('tells the listener no target') { written }
            end
          end

          describe 'call order' do
            let(:heir) { Object.new }
            let(:listener) { Object.new }

            before do
              stub(Roster::Listener).for(:rename) { heir }
              mock(heir).new(home, target, names) { listener }.ordered
              mock(listener).call.ordered
              mock(Files).mv(home, target).ordered
            end

            it('tells the listener before the folder moves') { written }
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
            end
          end
        end
      end
    end
  end
end
