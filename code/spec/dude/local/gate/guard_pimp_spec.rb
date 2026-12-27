require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/gate/guard'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Local::Gate::Guard do
  around do |example|
    Dir.mktmpdir do |dir|
      @tmp = File.realpath(dir)
      example.run
    end
  end

  let(:tmp) { @tmp }
  let(:claude) { "#{tmp}/.claude" }
  let(:cwd) { "#{tmp}/dev" }
  before { allow(Dir).to receive(:home).and_return(tmp) }
  let(:own) { "#{cwd}/.claude/silos/pimp/CLAUDE.local.md" }

  before do
    FileUtils.mkdir_p("#{claude}/sessions")
    File.write(
      "#{claude}/sessions/1.json",
      JSON.generate('sessionId' => 'sid', 'name' => 'pimp')
    )
    FileUtils.mkdir_p(File.dirname(own))
    File.write(own, "pimp rules\n")
  end

  def refusal_for(file_path)
    input = {
      'session_id' => 'sid', 'cwd' => cwd, 'tool_name' => 'Write',
      'tool_input' => { 'file_path' => file_path }
    }
    described_class.new(input, claude).refusal
  end

  it 'refuses pimp writing the dev root local' do
    expect(refusal_for("#{cwd}/CLAUDE.local.md"))
      .to eq(
        "Blocked: you can only write your own local: #{own}. " \
          "Send the line to the dude that owns #{cwd}/CLAUDE.local.md."
      )
  end

  it 'allows pimp writing its own local' do
    expect(refusal_for(own)).to be_nil
  end

  context 'when the dude dir exists without a local' do
    let(:dude) { "#{cwd}/.claude/silos/plum.kano" }

    before do
      File.write(
        "#{claude}/sessions/1.json",
        JSON.generate('sessionId' => 'sid', 'name' => 'plum.kano')
      )
      FileUtils.mkdir_p(dude)
    end

    let(:refusal) do
      "Blocked: you can only write your own local: " \
        "#{dude}/CLAUDE.local.md. " \
        "Send the line to the dude that owns #{cwd}/CLAUDE.local.md."
    end

    it 'refuses the root local' do
      expect(refusal_for("#{cwd}/CLAUDE.local.md")).to eq(refusal)
    end
  end
end
