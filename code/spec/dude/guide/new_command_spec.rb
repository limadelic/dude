require 'json'
require 'tmpdir'
require 'dude/guide/consent'

RSpec.describe 'a command added later' do
  let(:roster) do
    path = File.join(Dir.mktmpdir, 'roster.json')
    File.write(path, JSON.dump('silos' => {}, 'doms' => {}))
    path
  end

  before do
    allow(Dude::Transcript::DudeRegistry).to receive(:path).and_return(roster)
  end

  def refused?(line)
    expect { Dude::Guide::Typed.words(line) }
      .to raise_error(Dude::Guide::Reject) { expect(_1.status).to eq 422 }
  end

  context 'when zap is in the Commands list' do
    before do
      words = Dude::Commands::COMMANDS.words
      allow(Dude::Commands::COMMANDS).to receive(:words)
        .and_return([*words, 'zap'])
    end

    it('refuses dude zap') { refused?('dude zap') }

    it('refuses dude zap walter') { refused?('dude zap walter') }
  end

  context 'when zap is in the Cli words' do
    before do
      commands = Dude::Helpers::Cli.all_commands
      allow(Dude::Helpers::Cli).to receive(:all_commands)
        .and_return(commands.merge('zap' => nil))
    end

    it('refuses dude zap') { refused?('dude zap') }

    it('refuses dude za, a short form only the Cli words catch') do
      refused?('dude za')
    end
  end
end
