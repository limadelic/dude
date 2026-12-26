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

  def status = '{"base":{"s1":"x"},"days_left":3}'

  def put(path, text = path == 'status.json' ? status : path)
    File.write(File.join(@home, path), text)
  end

  def uninstall = described_class.new(@home, File.join(@home, 'dom')).run

  it 'moves the dude state, prints the folder and says nothing stayed' do
    put('status.json')
    expect { uninstall }
      .to output(
        /went to \S+\nNothing of dude stayed\.\n/
      ).to_stdout
    expect(File.exist?(File.join(@home, 'status.json'))).to be false
  end

  it 'names what is left in the dude folder by its path' do
    put('dude/restart')
    expect { uninstall }
      .to output(
        %r{Stayed: dude/restart; your files and Claude Code\n}
      ).to_stdout
  end

  it 'names a user file in the dude folder' do
    put('dude/notes.txt')
    expect { uninstall }
      .to output(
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

  it 'prints the folder line even when nothing was moved' do
    expect { uninstall }.to output(/went to \S+\nNothing of dude/).to_stdout
  end

  it 'names a silos folder with no row' do
    FileUtils.mkdir_p(File.join(@home, 'silos/old'))
    expect { uninstall }.to output(%r{Stayed: silos/old; your files}).to_stdout
  end

  it 'prints the folder and the Stayed line when a move fails' do
    put('status.json')
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    expect { uninstall }
      .to output(
        %r{went to \S+\nStayed: status.json \(cannot move\); your files}
      ).to_stdout
  end
  it 'says one line and goes on when a part fails' do
    put('status.json')
    error = StandardError.new('boom')
    allow(Dude::Uninstall::StateFiles).to receive(:new).and_raise(error)
    expect { uninstall }.to output(/went to \S+\n/).to_stdout
      .and output(/dude uninstall stopped: boom\n/).to_stderr
    expect(File.exist?(File.join(@home, 'status.json'))).to be true
  end

  it 'keeps the notes so far and names the rest as stopped' do
    allow(Dude::Uninstall::StateFiles).to receive(:new)
      .and_raise(StandardError.new('boom'))
    expect { uninstall }
      .to output(
        /Stayed: the rest \(uninstall stopped\); your files/
      ).to_stdout
  end

  it 'keeps the user own files byte for byte' do
    own = {
      'skills/mine/SKILL.md' => "# mine\n",
      'agents/mine.md' => "# agent\n",
      'hooks/mine.rb' => "puts 'mine'\n",
      'shell.zshrc' => "export MINE=1\n"
    }
    own.each do |path, text|
      FileUtils.mkdir_p(File.dirname(File.join(@home, path)))
      File.write(File.join(@home, path), text)
    end
    put('status.json')
    was = own.keys.to_h { [_1, File.binread(File.join(@home, _1))] }
    expect { uninstall }.to output.to_stdout
    expect(own.keys.to_h { [_1, File.binread(File.join(@home, _1))] })
      .to eq(was)
  end

  it 'does not say nothing stayed when a file stays' do
    put('dude/notes.txt')
    expect {
      uninstall
    }.to output(
      a_string_including('Stayed: dude/notes.txt')
        .and(satisfy { !_1.include?('Nothing of dude stayed') })
    ).to_stdout
  end

  it 'names a dude off file that the user wrote' do
    put('dude/off.json', '{"mine":1}')
    expect {
      uninstall
    }.to output(%r{Stayed: dude/off.json; your files}).to_stdout
    expect(File.exist?(File.join(@home, 'dude/off.json'))).to be true
  end

  it 'moves the dude bar files and names the user bar file' do
    bars = File.join(@home, 'dude', 'bars')
    %w[bar-one bar-two].each do |id|
      session = { 'session_id' => id }
      Dude::StatusLine::BarSnapshot.save(session, '{}', nil, {}, bars)
    end
    put('dude/bars/mine.json', '{"mine":1}')
    expect {
      uninstall
    }.to output(
      a_string_including('Stayed: dude/bars/mine.json')
        .and(satisfy { !_1.include?('dude/bars/bar-one.json') })
    ).to_stdout
    expect(File.exist?(File.join(@home, 'dude/bars/bar-one.json'))).to be false
    expect(File.exist?(File.join(@home, 'dude/bars/mine.json'))).to be true
  end
end
