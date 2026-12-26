require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe 'help at a width of 80' do
  before { ENV['THOR_COLUMNS'] = '80' }
  after { ENV.delete('THOR_COLUMNS') }

  def help_of(*words)
    $stdout = out = StringIO.new
    Dude::Helpers::Cli.start(['help', *words])
    out.string
  ensure
    $stdout = STDOUT
  end

  it 'prints no command name with _command in the help of dude' do
    expect(help_of).not_to include('_command')
  end

  it 'prints no cut line in the help of dude' do
    expect(help_of).not_to include('...')
  end

  %w[dudes background_tasks transcript recap].each do |sub|
    it "prints the real commands in the help of #{sub}" do
      expect(help_of(sub)).not_to include('_command')
      expect(help_of(sub)).not_to include('...')
    end
  end

  it 'prints the whole help of every command' do
    Dude::Helpers::Cli.all_commands.each_key do |name|
      text = help_of(name)
      expect(text).not_to include('_command'), name
      expect(text).not_to include('...'), name
    end
  end
end
