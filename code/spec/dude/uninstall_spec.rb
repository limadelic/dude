require_relative '../spec_helper'
require 'dude/uninstall'

describe Dude::Uninstall do
  include RR::DSL

  let(:sut) { described_class.new(steps, dirs) }
  let(:steps) { Object.new }
  let(:dirs) { Object.new }
  let(:left) { [] }
  let(:fault) { nil }
  let(:folder) { '/f' }
  let(:went) { "dude state went to #{folder}\n" }
  let(:nothing) { "#{went}Nothing of dude stayed.\n" }

  before do
    stub(dirs).mktmpdir('dude_uninstall') { folder }
    stub(steps).run('/f', []) do |_, notes|
      notes.concat(left)
      raise fault if fault
    end
  end

  it 'prints the folder and says nothing stayed' do
    expect { sut.run }.to output(nothing).to_stdout
  end

  context 'when files stay' do
    let(:left) { %w[a b a] }
    let(:stayed) { "#{went}Stayed: a; b; your files and Claude Code\n" }

    it 'names each one time' do
      expect { sut.run }.to output(stayed).to_stdout
    end
  end

  context 'when a part fails' do
    let(:left) { ['a'] }
    let(:fault) { IOError.new('boom') }
    let(:rest) { 'the rest (uninstall stopped)' }
    let(:why) { "dude uninstall stopped: boom\n" }
    let(:stayed) { "#{went}Stayed: a; #{rest}; your files and Claude Code\n" }

    it 'keeps the notes so far and names the rest' do
      expect { sut.run }.to output(stayed).to_stdout.and output.to_stderr
    end

    it 'says why' do
      expect { sut.run }.to output(why).to_stderr.and output.to_stdout
    end

    it 'moves no file after the failure' do
      dont_allow(Dude::Uninstall::Mover).move
      expect { sut.run }.to output.to_stdout.and output.to_stderr
    end
  end

  describe '.run' do
    before do
      stub(Dir).home { '/u' }
      stub(Dude::Local::Session).home { '/h' }
      stub(Dir).mktmpdir('dude_uninstall') { '/f' }
      stub(Dude::Uninstall::Steps).new('/h', '/u/dom') { steps }
    end

    it 'takes the home of the session and the dom folder' do
      expect { described_class.run }.to output(nothing).to_stdout
    end
  end
end
