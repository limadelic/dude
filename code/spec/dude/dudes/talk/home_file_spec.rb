require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/home_file'

require 'tmpdir'

describe Dude::Dudes::Talk::HomeFile do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:home) { File.join(@dir, 'fig home') }
  let(:path) { File.join(home, 'CLAUDE.md') }
  let(:registry) { File.join(@dir, 'roster.json') }
  let(:rows) { { 'fig' => { 'home' => home } } }
  let(:sut) { described_class.new(path, registry) }

  before do
    FileUtils.mkdir_p(home)
    File.write(registry, JSON.generate('silos' => rows))
  end

  context 'when the folder is the home of a roster row' do
    before { File.write(path, "You are fig.\n") }

    it 'prints the path line of the file, then the file' do
      expect { sut.call }
        .to output("Your CLAUDE.md: #{path}\nYou are fig.\n").to_stdout
    end

    context 'when the file is over 10000 bytes' do
      before { File.write(path, 'x' * 10_001) }

      it 'prints the path line, then a pointer to the file' do
        pointer = "Read #{path} now, all of it, before you do anything else."
        expect { sut.call }
          .to output("Your CLAUDE.md: #{path}\n#{pointer}\n").to_stdout
      end
    end

    context 'when the file is exactly 10000 bytes' do
      before { File.write(path, 'x' * 10_000) }

      it 'prints the path line, then the file' do
        text = "Your CLAUDE.md: #{path}\n#{'x' * 10_000}\n"
        expect { sut.call }.to output(text).to_stdout
      end
    end

    context 'when the file is the local of the dude' do
      let(:path) { File.join(home, 'CLAUDE.local.md') }

      before { File.write(path, "# fig\n") }

      it 'prints the local path line with its rule, then the file' do
        line = "Your local: #{path}. Your riley, todos and rules go in it, " \
               'and in no other CLAUDE.local.md.'
        expect { sut.call }.to output("#{line}\n# fig\n").to_stdout
      end
    end
  end

  context 'when a row has no home and the folder is the current folder' do
    let(:rows) { { 'fig' => { 'home' => '/other' }, 'ghost' => {} } }

    before { File.write(path, 'You are fig.') }

    it 'prints one line that says to open claude there, not the file' do
      text = "not a dude of this machine: #{home}; " \
             'open claude there and answer the trust prompt'
      Dir.chdir(home) do
        expect { sut.call }.to output("#{text}\n").to_stdout
      end
    end
  end

  context 'when the folder is not the home of any row' do
    let(:rows) { { 'fig' => { 'home' => '/other' } } }

    before { File.write(path, 'You are fig.') }

    it 'prints one line that says to open claude there' do
      text = "not a dude of this machine: #{home}; " \
             'open claude there and answer the trust prompt'
      expect { sut.call }.to output("#{text}\n").to_stdout
    end
  end

  context 'when the file is missing' do
    it 'prints nothing' do
      expect { sut.call }.to output('').to_stdout
    end
  end

  context 'when the roster is missing' do
    before do
      File.write(path, 'You are fig.')
      FileUtils.mv(registry, File.join(@dir, 'moved.json'))
    end

    it 'prints the stranger line' do
      expect { sut.call }.to output(/not a dude of this machine/).to_stdout
    end
  end
end
