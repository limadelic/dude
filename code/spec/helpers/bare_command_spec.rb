require_relative '../spec_helper'
require 'dude/helpers/bare_command'
require 'dude/helpers/cli'
require 'fileutils'
require 'tmpdir'

describe Dude::Helpers::BareCommand do
  let(:text) do
    <<~MD
      # Rules

      ## Shortcuts

      - kld

      ## Plan mode

      - use plans as scratch pads
    MD
  end

  around do |example|
    Dir.mktmpdir do |home|
      saved = ENV.fetch('HOME', nil)
      ENV['HOME'] = home
      FileUtils.mkdir_p(File.join(home, '.claude'))
      File.write(File.join(home, '.claude', 'CLAUDE.md'), text)
      example.run
    ensure
      ENV['HOME'] = saved
    end
  end

  def refused(*words)
    sentence = Dude::Sentence.new(['@', 'dew', 'global', *words])
    described_class.new(sentence).refused?
  end

  context 'when global is followed by one word' do
    it 'refuses a section name' do
      expect(refused('shortcuts')).to be true
    end

    it 'refuses a part of a section name in any case' do
      expect(refused('SHORT')).to be true
    end

    it 'sends a word that finds no section' do
      expect(refused('warming')).to be false
    end
  end

  context 'when global is followed by more than one word' do
    it 'sends the words, even when they name a section' do
      expect(refused('plan', 'mode')).to be false
    end
  end
end
