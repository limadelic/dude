require_relative '../spec_helper'
require 'dude/helpers/bare_command'
require 'dude/helpers/sentence_command'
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

  def refused_after_name(*words)
    sentence = Dude::Sentence.new(['@', 'dew', *words])
    described_class.new(sentence).refused?
  end

  context 'when a command word stands alone after a name' do
    [
      'abide', 'abided', 'sub', 'unpub', 'pub', 'tcr', 'transcript',
      'hooks', 'recap'
    ].each do |word|
      it "refuses #{word}" do
        expect(refused_after_name(word)).to be true
      end
    end

    %w[ask tell reply].each do |word|
      it "sends #{word}" do
        expect(refused_after_name(word)).to be false
      end
    end
  end

  context 'when a no-name word is followed by a word' do
    %w[pub sub unpub abided].each do |word|
      it "refuses #{word} with a word after it" do
        expect(refused_after_name(word, 'x')).to be true
      end
    end
  end

  context 'when a command word takes exactly the words that follow it' do
    [
      %w[news 5], %w[hooks on], %w[hooks off], %w[cat riley],
      %w[transcript scan]
    ].each do |words|
      it "refuses #{words.join(' ')}" do
        expect(refused_after_name(*words)).to be true
      end
    end
  end

  context 'when a gone word comes' do
    [%w[dudes], %w[dudes list], %w[silos]].each do |words|
      it "is gone: #{words.join(' ')}" do
        expect(described_class.new(Dude::Sentence.new(words))).to be_gone
      end
    end
  end

  context 'when a command word is followed by free text' do
    [
      %w[abide by the rules], %w[recap the day], %w[global warming],
      %w[hello]
    ].each do |words|
      it "sends #{words.join(' ')}" do
        expect(refused_after_name(*words)).to be false
      end
    end
  end

  context 'when a set is followed by a command word alone' do
    it 'refuses recap' do
      sentence = Dude::Sentence.new(%w[loops recap])
      expect(described_class.new(sentence).refused?).to be true
    end
  end

  def unknown_after_name(*words)
    sentence = Dude::Sentence.new(['@', 'dew', *words])
    described_class.new(sentence)
  end

  context 'when a command word is followed by one word it does not know' do
    [
      %w[eli rules], %w[eli nonsense], %w[todo x], %w[bar nope],
      %w[hooks please], %w[news please], %w[tcr this]
    ].each do |words|
      it "refuses #{words.join(' ')}" do
        expect(unknown_after_name(*words).refused?).to be true
      end

      it "prints the help line for #{words.join(' ')}" do
        expect(unknown_after_name(*words).unknown_word?).to be true
      end
    end

    it 'keeps the takes-no-name refusal for a word it knows' do
      words = ['@', 'dew', 'bar', 'brain']
      expect(unknown_after_name('bar', 'brain').unknown_word?).to be false
      expect(Dude::Helpers::SentenceCommand.new(words, nil).refusal)
        .to eq 'bar takes no name'
    end
  end

  context 'when a command word has no help line' do
    %w[list message].each do |word|
      it "sends #{word} followed by one unknown word" do
        expect(unknown_after_name(word, 'tasks').refused?).to be false
      end
    end

    it 'names the command words with no help line' do
      missing = Dude::Commands::COMMANDS.words.select do |word|
        Dude::SentenceHelp.line(word).nil?
      end
      expect(missing).to eq %w[list message]
    end

    it 'refuses an unknown word only with a help line, never with nil' do
      Dude::Commands::COMMANDS.words.each do |word|
        next unless unknown_after_name(word, 'zzzzz').unknown_word?

        expect(Dude::SentenceHelp.line(word)).not_to be_nil, word
      end
    end
  end

  context 'when a command word is followed by more than one word' do
    [%w[loops please stop now], %w[donny of]].each do |words|
      it "sends #{words.join(' ')}" do
        expect(unknown_after_name(*words).refused?).to be false
      end
    end
  end
end
