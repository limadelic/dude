require_relative '../../spec_helper'
require 'dude/texts/local_file'
require 'dude/grammar/section_name'
require 'stringio'

describe Dude::Texts::LocalFile do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:own) { Object.new }
  let(:document) { Object.new }
  let(:file) { '/fixture/dude/CLAUDE.local.md' }

  before do
    $stderr = StringIO.new
    stub(Dude::Helpers).registry { :registry }
    stub(Dude::Helpers::CallerLocal).new(:registry) { own }
  end

  after { $stderr = STDERR }

  context 'with a session name' do
    let(:file) { '/fixture/sprig/CLAUDE.local.md' }

    before do
      stub(own).name { 'sprig' }
      stub(own).path { file }
      mock(Dude::Texts::Document).new(file, anything, anything) { document }
      stub(document).run(%w[todo])
    end

    it 'prints the todo of the caller' do
      expect { sut.run(%w[todo]) }.not_to raise_error
    end
  end

  context 'in a plain shell' do
    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub(Dude::Local::Resolver).path_of('dude') { file }
      mock(Dude::Texts::Document).new(file, anything, anything) { document }
      stub(document).run(%w[todo])
    end

    it 'prints the todo of dude' do
      expect { sut.run(%w[todo]) }.not_to raise_error
    end
  end

  context 'in a plain shell with no dude' do
    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub(Dude::Local::Resolver).path_of('dude') { nil }
    end

    let(:message) { 'No local for dude: ask dude to add your row.' }

    it 'says there is no local for dude' do
      expect { sut.run(%w[todo]) }.to raise_error(SystemExit, message)
    end
  end

  context 'with no session and no default' do
    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { nil }
    end

    it 'says there is no session' do
      expect { sut.run(%w[todo]) }
        .to raise_error(SystemExit, 'failed: no session')
    end
  end

  context 'in a plain shell with no words' do
    before do
      stub(own).name { nil }
      stub(Dude::Grammar::SectionName).default { 'dude' }
      stub($stdin).tty? { true }
    end

    it 'says there is no session' do
      expect { sut.run([]) }.to raise_error(SystemExit, 'failed: no session')
    end
  end
end
