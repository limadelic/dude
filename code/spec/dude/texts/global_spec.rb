require_relative '../../spec_helper'
require 'dude/texts/global'
require 'fileutils'
require 'tmpdir'

describe Dude::Texts::Global do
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
        expect(message)
          .to eq(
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

    it 'prints a bad byte as it is in the file' do
      bytes = "# Bad\n\nBad byte: \xFF here.\n".b
      File.binwrite(file, bytes)
      expect(bytes_of { sut.run(['bad']) }).to eq bytes
    end

    it 'prints a bad byte and an emoji as they are in the whole file' do
      bytes = "# Bad\n\nBad byte: \xFF here. 🌊\n".b
      File.binwrite(file, bytes)
      expect(bytes_of { sut.run([]) }).to eq bytes
      expect(bytes_of { sut.run(['bad']) }).to eq bytes
    end

    it 'prints a hash line in a code fence inside a section' do
      File.write(file, "# Fenced\n\n```\n# not a heading\n```\n\n# After\n")
      expect { sut.run(['fenced']) }
        .to output("# Fenced\n\n```\n# not a heading\n```\n").to_stdout
    end

    it 'never changes the file' do
      expect { sut.run(['baby', 'steps']) }.to output(/BABY STEPS/).to_stdout
      expect { sut.run([]) }.to output(/Rules/).to_stdout
      expect(File.read(file)).to eq text
    end

    it 'puts nothing in the home' do
      before = home_files
      expect { sut.run([]) }.to output(text).to_stdout
      expect(home_files).to eq before
    end

    it 'reads a line added to the file after an earlier read' do
      expect { sut.run(['git']) }.to output(/push the branch/).to_stdout
      added = "- never commit to main\n- abide: send a minion"
      File.write(file, text.sub('- never commit to main', added))
      expect { sut.run(['git']) }.to output(/- abide: send a minion/).to_stdout
    end

    it 'says it cannot read a file it cannot open' do
      File.chmod(0, file)
      failure([]) do |message|
        expect(message).to eq 'cannot read the global CLAUDE.md'
      end
    end

    it 'closes a fence only with the same mark' do
      File.write(file, "```\n~~~\n```\n\n# After\n\n- later\n")
      expect { sut.run(['after']) }.to output("# After\n\n- later\n").to_stdout
    end

    it 'closes a fence only with a mark as long as its opening' do
      File.write(file, <<~MD)
        ````
        ```
        # not a heading
        ````

        # After

        - later
      MD
      expect { sut.run(['after']) }.to output("# After\n\n- later\n").to_stdout
    end

    it 'does not close a fence with a line that has text after the mark' do
      File.write(file, "```\n```ruby\n# not a heading\n```\n")
      failure(['not', 'a', 'heading']) do |message|
        expect(message).to eq 'no section named not a heading'
      end
    end
  end

  def bytes_of
    original, $stdout = $stdout, StringIO.new
    yield
    $stdout.string.b
  ensure
    $stdout = original
  end

  def home_files
    paths = Dir.glob(File.join(Dir.home, '**', '*'), File::FNM_DOTMATCH)
    paths.reject { |path| File.directory?(path) }
      .to_h { |path| [path, File.binread(path)] }
  end
end
