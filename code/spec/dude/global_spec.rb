require_relative '../spec_helper'
require 'dude/global'
require 'fileutils'
require 'tmpdir'

describe Dude::Global do
  let(:sut) { described_class.new }
  let(:file) { File.join(Dir.home, '.claude', 'CLAUDE.md') }
  let(:text) do
    <<~MD
      # Rules

      Words before any section.

      # DELEGATE like a BOSS (ABIDE)

      ## BABY STEPS

      - break it small

      ## Haiku

      - legwork goes to minions

      # GIT

      - never commit to main

      ## Git flow

      - push the branch when done

      # PLAN MODE

      - never enter plan mode on your own

      ## Plan mode notes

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

  def failure(words)
    expect { sut.run(words) }.to raise_error(SystemExit) do |error|
      expect(error.status).to eq 1
      yield error.message
    end
  end

  describe '#run' do
    it 'prints the whole file with no words' do
      expect { sut.run([]) }.to output(text).to_stdout
    end

    it 'prints a section found by a part of its heading' do
      expect { sut.run(['baby']) }.to output(<<~MD).to_stdout
        ## BABY STEPS

        - break it small
      MD
    end

    it 'prints a section with its sub sections' do
      expect { sut.run(['abide']) }.to output(<<~MD).to_stdout
        # DELEGATE like a BOSS (ABIDE)

        ## BABY STEPS

        - break it small

        ## Haiku

        - legwork goes to minions
      MD
    end

    it 'prints the heading equal to the words first' do
      expect { sut.run(['git']) }.to output(<<~MD).to_stdout
        # GIT

        - never commit to main

        ## Git flow

        - push the branch when done
      MD
    end

    it 'joins several words to find a heading' do
      expect { sut.run(['plan', 'mode']) }.to output(<<~MD).to_stdout
        # PLAN MODE

        - never enter plan mode on your own

        ## Plan mode notes

        - use plans as scratch pads
      MD
    end

    it 'names the headings when a part is in more than one' do
      failure(['plan']) do |message|
        expect(message).to eq(
          'more than one section named plan: PLAN MODE, Plan mode notes'
        )
      end
    end

    it 'says no section when no heading has the words' do
      failure(['nothing']) do |message|
        expect(message).to eq 'no section named nothing'
      end
    end

    it 'says no global file when there is none' do
      File.delete(file)
      failure([]) { |message| expect(message).to eq 'no global CLAUDE.md' }
    end

    it 'keeps a hash line in a code fence out of the headings' do
      File.write(file, "```\n# not a heading\n```\n")
      failure(['not', 'a', 'heading']) do |message|
        expect(message).to eq 'no section named not a heading'
      end
    end

    it 'replaces a bad byte and keeps the rest' do
      File.binwrite(file, "# Bad\n\nBad byte: \xFF here.\n".b)
      expected = "# Bad\n\nBad byte: \uFFFD here.\n"
      expect { sut.run(['bad']) }.to output(expected).to_stdout
    end
  end
end
