require_relative '../spec_helper'
require 'dude/uninstall'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall do
  around do |example|
    Dir.mktmpdir do |dir|
      @home = File.realpath(dir)
      FileUtils.mkdir_p(File.join(@home, 'dude'))
      File.write(File.join(@home, 'settings.json'), '{}')
      example.run
    end
  end

  def put(path, text = path)
    File.write(File.join(@home, path), text)
  end

  def uninstall = described_class.new(@home).run

  it 'moves the dude state, prints the folder and says nothing stayed' do
    put('status.json')
    expect { uninstall }.to output(
      /went to \S+\nNothing of dude stayed\.\n/
    ).to_stdout
    expect(File.exist?(File.join(@home, 'status.json'))).to be false
  end

  it 'names what is left in the dude folder by its path' do
    put('dude/restart')
    expect { uninstall }.to output(
      %r{Stayed: dude/restart; your files and Claude Code\n}
    ).to_stdout
  end

  it 'names a user file in the dude folder' do
    put('dude/notes.txt')
    expect { uninstall }.to output(
      %r{Stayed: dude/notes.txt; your files}
    ).to_stdout
  end

  it 'names the roster by its path' do
    put('dude/roster.json', '{}')
    expect {
      uninstall
    }.to output(%r{Stayed: dude/roster.json; your files}).to_stdout
  end

  it 'keeps the record when a recorded line is still in settings' do
    status = { 'type' => 'command', 'command' => '/x/dude status_line' }
    put('settings.json', JSON.generate('statusLine' => status))
    put('dude/settings.json', JSON.generate('statusLine' => status))
    File.chmod(0o444, File.join(@home, 'settings.json'))
    expect { uninstall }.to output(%r{Stayed: .*dude/settings.json}).to_stdout
    expect(File.exist?(File.join(@home, 'dude/settings.json'))).to be true
  end

  it 'removes the dude folder when it is empty' do
    expect { uninstall }.to output(/Nothing of dude/).to_stdout
    expect(Dir.exist?(File.join(@home, 'dude'))).to be false
  end

  it 'leaves a dude folder that is a link' do
    dude = File.join(@home, 'dude')
    FileUtils.mv(dude, File.join(@home, 'elsewhere'))
    File.symlink(File.join(@home, 'elsewhere'), dude)
    expect { uninstall }.to output(/Nothing of dude/).to_stdout
    expect(File.symlink?(dude)).to be true
  end

  it 'removes the folder it made when nothing was moved or copied' do
    before = Dir.glob(File.join(Dir.tmpdir, 'dude_uninstall*'))
    expect { uninstall }.to output(/Nothing of dude/).to_stdout
    expect(
      Dir.glob(
        File.join(
          Dir.tmpdir,
          'dude_uninstall*'
        )
      ) - before
    ).to be_empty
  end
end
