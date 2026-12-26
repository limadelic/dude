require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/rename'

describe Dude::Dudes::Moves::Relocate::Rename do
  include RR::DSL

  let(:sut) { described_class.new(home, names) }
  let(:home) { '/fixture/fig/.claude/silos/otter' }
  let(:target) { '/fixture/fig/.claude/silos/wren' }
  let(:names) do
    {
      'fig.otter' => 'fig.wren',
      'fig.otter ⑂ dew' => 'fig.wren ⑂ dew',
      'fig.otter ⑂ ox' => 'fig.wren ⑂ ox'
    }
  end
  let(:locale) { Encoding::UTF_8 }
  let(:agent_old) { "#{home}/.claude/agents/otter.md" }
  let(:agent_new) { "#{home}/.claude/agents/wren.md" }
  let(:agent) { "---\nname: otter\ndescription: x\n---\nname: otter\n" }
  let(:agent_renamed) { "---\nname: wren\ndescription: x\n---\nname: otter\n" }
  let(:locals_path) { "#{home}/CLAUDE.local.md" }
  let(:locals) do
    "# Locals\n\n- fig.otter ⑂ dew: #{home}/dew.md\n" \
      "- fig.otter ⑂ ox: #{home}x/dew.md\n- plum: /fixture/plum.md\n" \
      "\n# Notes\n- fig.otter: #{home}/x.md\n"
  end
  let(:locals_renamed) do
    "# Locals\n\n- fig.wren ⑂ dew: #{target}/dew.md\n" \
      "- fig.wren ⑂ ox: #{home}x/dew.md\n- plum: /fixture/plum.md\n" \
      "\n# Notes\n- fig.otter: #{home}/x.md\n"
  end
  let(:files) { { agent_old => agent, locals_path => locals } }
  let(:aliases) { {} }
  let(:gone) { [] }

  before do
    stub(File).exist? { |path| files.key?(path) }
    stub(File).read do |path, options = {}|
      files.fetch(path).dup.force_encoding(options.fetch(:encoding, locale))
    end
    stub(File).write { |path, text| files[path] = text }
    stub(File).rename { |from, to| files[to] = files.delete(from) }
    stub(File).identical? do |dir, folder|
      aliases.fetch(dir, dir) == folder && !gone.include?(folder)
    end
  end

  describe 'homes' do
    it 'moves a folder named with the last part of the old name' do
      expect(sut.homes).to eq(home => target)
    end

    context 'with the full old name' do
      let(:home) { '/fixture/fig/.claude/silos/fig.otter' }
      let(:target) { '/fixture/fig/.claude/silos/fig.wren' }

      it 'moves it to the full new name' do
        expect(sut.homes).to eq(home => target)
      end
    end

    context 'under a parent that is not silos' do
      let(:home) { '/fixture/fig/otter' }

      it 'does not move' do
        expect(sut.homes).to eq({})
      end
    end

    context 'under dudes with another name' do
      let(:home) { '/fixture/fig/.claude/silos/plum' }

      it 'does not move' do
        expect(sut.homes).to eq({})
      end
    end

    context 'under dudes with a new name' do
      let(:home) { '/fixture/x/.claude/dudes/otter' }
      let(:target) { '/fixture/x/.claude/dudes/fox' }
      let(:names) { { 'otter' => 'fox' } }

      it 'moves the folder to the new name under dudes' do
        expect(sut.homes).to eq(home => target)
      end
    end

    context 'when the home is shared with another dude' do
      let(:sut) { described_class.new(home, names, true) }

      it 'does not move' do
        expect(sut.homes).to eq({})
      end
    end
  end

  describe 'agents' do
    context 'when the home is shared with another dude' do
      let(:sut) { described_class.new(home, names, true) }

      it 'keeps the agent file' do
        expect(sut.agents).to eq({})
      end
    end

    it 'maps the last part when only that file is there' do
      expect(sut.agents).to eq('otter' => 'wren')
    end

    context 'with the full name file' do
      let(:files) { { "#{home}/.claude/agents/fig.otter.md" => agent } }

      it 'maps the full old name to the full new name' do
        expect(sut.agents).to eq('fig.otter' => 'fig.wren')
      end
    end

    context 'with both files' do
      let(:files) do
        {
          agent_old => agent,
          "#{home}/.claude/agents/fig.otter.md" => agent
        }
      end

      it 'maps both names' do
        expect(sut.agents).to eq('otter' => 'wren', 'fig.otter' => 'fig.wren')
      end
    end

    context 'without an agent file' do
      let(:files) { {} }

      it 'is empty' do
        expect(sut.agents).to eq({})
      end
    end

    context 'under a parent that is not silos' do
      let(:home) { '/fixture/fig/otter' }

      it 'is empty' do
        expect(sut.agents).to eq({})
      end
    end
  end

  describe 'call' do
    before { stub(FileUtils).mv { |from, _to| gone << from } }

    it 'moves the folder from the old home to the target' do
      mock(FileUtils).mv(home, target)
      sut.call
    end

    it 'renames the agent file to the last part of the new name' do
      sut.call
      expect(files.keys.grep(/agents/)).to eq([agent_new])
    end

    it 'sets the last part of the new name on the frontmatter name line' do
      sut.call
      expect(files[agent_new]).to eq(agent_renamed)
    end

    context 'with a name line only in the body of the agent file' do
      let(:agent) { "---\ndescription: x\n---\nname: otter\n" }

      it 'keeps the body as it is' do
        sut.call
        expect(files[agent_new]).to eq(agent)
      end
    end

    it 'renames the fork rows and their home paths in Locals' do
      sut.call
      expect(files[locals_path]).to eq(locals_renamed)
    end

    context 'when the Locals heading has two hashes' do
      let(:locals) do
        "## Locals\n\n- fig.otter ⑂ dew: #{home}/dew.md\n"
      end
      let(:locals_renamed) do
        "## Locals\n\n- fig.wren ⑂ dew: #{target}/dew.md\n"
      end

      it 'renames the fork rows under it' do
        sut.call
        expect(files[locals_path]).to eq(locals_renamed)
      end
    end

    context 'with a row that reaches the home through a symlink' do
      let(:aliases) { { '/fixture/alias/otter' => home } }
      let(:locals) do
        "# Locals\n\n- fig.otter ⑂ dew: /fixture/alias/otter/dew.md\n"
      end
      let(:locals_renamed) do
        "# Locals\n\n- fig.wren ⑂ dew: #{target}/dew.md\n"
      end

      it 'moves the row path to the target' do
        sut.call
        expect(files[locals_path]).to eq(locals_renamed)
      end
    end

    context 'with a prose row named like a renamed fork' do
      let(:aliases) { { '.' => home } }
      let(:locals) do
        "# Locals\n\n- dew: Get dew working first.\n" \
          "- fig.otter ⑂ dew: #{home}/dew.md\n"
      end
      let(:locals_renamed) do
        "# Locals\n\n- dew: Get dew working first.\n" \
          "- fig.wren ⑂ dew: #{target}/dew.md\n"
      end

      it 'keeps the prose row and renames the local row' do
        sut.call
        expect(files[locals_path]).to eq(locals_renamed)
      end
    end

    context 'with a row under a symlink that is not the home' do
      let(:locals) { "# Locals\n\n- fig.otter ⑂ dew: /fixture/other/dew.md\n" }
      let(:locals_renamed) do
        "# Locals\n\n- fig.wren ⑂ dew: /fixture/other/dew.md\n"
      end

      it 'keeps the row path' do
        sut.call
        expect(files[locals_path]).to eq(locals_renamed)
      end
    end

    context 'with a short fork name and the fork renamed to another fork' do
      let(:names) { { 'otter ⑂ dew' => 'otter ⑂ fig' } }
      let(:locals) { "# Locals\n\n- dew: /fixture/dew.md\n" }
      let(:locals_renamed) { "# Locals\n\n- fig: /fixture/dew.md\n" }

      it 'renames the short row to the new short name' do
        sut.call
        expect(files[locals_path]).to eq(locals_renamed)
      end

      context 'with the full fork row' do
        let(:locals) { "# Locals\n\n- otter ⑂ dew: /fixture/dew.md\n" }
        let(:locals_renamed) { "# Locals\n\n- otter ⑂ fig: /fixture/dew.md\n" }

        it 'renames the full row to the new full name' do
          sut.call
          expect(files[locals_path]).to eq(locals_renamed)
        end
      end
    end

    context 'with a short fork name and the fork renamed to a plain name' do
      let(:names) { { 'otter ⑂ dew' => 'plum' } }
      let(:locals) do
        "# Locals\n\n- dew: /fixture/dew.md\n- otter ⑂ dew: /fixture/dew.md\n"
      end
      let(:locals_renamed) do
        "# Locals\n\n- plum: /fixture/dew.md\n- plum: /fixture/dew.md\n"
      end

      it 'renames both rows to the plain name' do
        sut.call
        expect(files[locals_path]).to eq(locals_renamed)
      end
    end

    context 'with a plain rename and a fork renamed under it' do
      let(:names) { { 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' } }
      let(:locals) do
        "# Locals\n\n- dew: /fixture/dew.md\n" \
          "- otter ⑂ dew: /fixture/dew.md\n- otter: /fixture/otter.md\n"
      end
      let(:locals_renamed) do
        "# Locals\n\n- dew: /fixture/dew.md\n" \
          "- wren ⑂ dew: /fixture/dew.md\n- wren: /fixture/otter.md\n"
      end

      it 'keeps the short row and renames the full fork row' do
        sut.call
        expect(files[locals_path]).to eq(locals_renamed)
      end
    end

    context 'with the full name agent file' do
      let(:files) { { "#{home}/.claude/agents/fig.otter.md" => agent } }

      it 'renames it to the full new name' do
        sut.call
        expect(files.keys.grep(/agents/)).to eq(
          ["#{home}/.claude/agents/fig.wren.md"]
        )
      end
    end

    context 'without an agent file' do
      before { files.delete(agent_old) }

      it 'keeps the local file and writes no agent file' do
        sut.call
        expect(files.keys).to eq([locals_path])
      end
    end

    context 'without a local file' do
      before { files.delete(locals_path) }

      it 'moves the agent file and writes no local file' do
        sut.call
        expect(files.keys).to eq([agent_new])
      end
    end

    context 'under a parent that is not silos' do
      let(:home) { '/fixture/fig/otter' }
      let(:target) { home }

      it 'does not move the folder' do
        dont_allow(FileUtils).mv
        sut.call
      end

      it 'keeps the agent file' do
        sut.call
        expect(files[agent_old]).to eq(agent)
      end

      it 'renames the fork rows and keeps their paths' do
        sut.call
        expect(files[locals_path]).to eq(locals_renamed)
      end
    end

    describe 'read under a C locale' do
      let(:locale) { Encoding::US_ASCII }

      it 'reads the Locals file as UTF-8 and keeps the ⑂' do
        sut.call
        expect(files[locals_path]).to eq(locals_renamed)
      end
    end
  end
end
