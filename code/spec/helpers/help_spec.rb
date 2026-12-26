require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe 'help at a width of 80' do
  before { ENV['THOR_COLUMNS'] = '80' }
  after { ENV.delete('THOR_COLUMNS') }

  def capture(*argv)
    original, $stdout = $stdout, StringIO.new
    Dude::Helpers::Cli.start(argv)
    $stdout.string
  ensure
    $stdout = original
  end

  def help_of(*words) = capture('help', *words)

  it 'prints no command name with _command in the help of dude' do
    expect(help_of).not_to include('_command')
  end

  it 'prints no cut line in the help of dude' do
    expect(help_of).not_to include('...')
  end

  Dude::Helpers::Cli.subcommand_classes.each do |sub, klass|
    it "prints the real commands in the help of #{sub}" do
      [help_of(sub), capture(sub, 'help')].each do |text|
        expect(text).not_to include('_command')
        expect(text).not_to include('...')
      end
    end

    klass.all_commands.each_key do |name|
      it "prints the whole help of #{sub} #{name}" do
        text = capture(sub, 'help', name)
        expect(text).not_to include('_command'), name
        expect(text).not_to include('...'), name
      end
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
