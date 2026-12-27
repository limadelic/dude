require_relative '../../spec_helper'
require 'dude/texts/document'

describe Dude::Texts::Document do
  include RR::DSL

  let(:file) { '/fixture/CLAUDE.local.md' }
  let(:exists) { true }
  let(:content) { text }
  let(:text) { "# Local\n\n## Riley\n\nkeep it\n\n## Todo\n\n- one\n" }
  let(:riley) { "## Riley\n\nkeep it\n" }
  let(:nope) { 'no section named nope' }
  let(:cannot) { 'cannot read' }
  let(:none) { 'no section named riley' }
  let(:sut) { described_class.new(file, 'no local', 'cannot read') }

  before do
    stub(File).file?(file) { exists }
    stub(File).binread(file) { content }
  end

  def run_with(words) = expect { sut.run(words) }

  def exits(words, msg) = run_with(words).to raise_error(SystemExit, msg)

  def printed(words)
    expect do
      sut.run(words)
    rescue SystemExit
      nil
    end
  end

  it('prints the whole local') { printed([]).to output(text).to_stdout }

  it('prints one section') { printed(%w[riley]).to output(riley).to_stdout }

  it('prints by part') { printed(%w[ril]).to output(riley).to_stdout }
  it('prints by a middle part') { printed(%w[ley]).to output(riley).to_stdout }

  it('finds a section') { expect(sut.found?(%w[riley])).to be true }

  it('finds no missing section') { expect(sut.found?(%w[nope])).to be false }

  it('aborts') { run_with(%w[nope]).to raise_error(SystemExit, nope) }

  context 'with a title that is part of another' do
    let(:text) { "## Rule\n\nshort\n\n## Rules\n\nlong\n" }
    let(:short) { "## Rule\n\nshort\n" }

    it('prints the exact') { printed(%w[rule]).to output(short).to_stdout }
  end

  context 'with two sections that match' do
    let(:text) { "## Rules\n\n## Rulers\n" }
    let(:both) { 'more than one section named rule: Rules, Rulers' }

    it('aborts') { run_with(%w[rule]).to raise_error(SystemExit, both) }
    it('finds none') { expect(sut.found?(%w[rule])).to be false }
  end

  context 'with a section at the end and no newline' do
    let(:text) { "# Local\n\n## Riley\n\nkeep it" }

    it('ends with newline') { printed(%w[riley]).to output(riley).to_stdout }
  end

  context 'with a heading inside a fence' do
    let(:text) { "```\ncode\n## Riley\n```\n" }

    it('is not a section') { exits(%w[riley], none) }
  end

  context 'with a section after a fence' do
    let(:text) { "```\n## Todo\n```\n\n## Riley\n\nkeep it\n" }

    it('finds after a fence') { printed(%w[riley]).to output(riley).to_stdout }
  end

  context 'with no file' do
    let(:exists) { false }

    it('says missing') { run_with([]).to raise_error(SystemExit, 'no local') }
    it('finds none') { expect(sut.found?(%w[riley])).to be false }
  end

  context 'with a file that cannot be read' do
    let(:content) { raise Errno::EACCES }

    it('says unreadable') { run_with([]).to raise_error(SystemExit, cannot) }
  end
end
