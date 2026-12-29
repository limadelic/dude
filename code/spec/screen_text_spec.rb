require_relative '../features/support/run/screen_text'

module Spec
  RSpec.describe ScreenText do
    let(:sut) { Object.new.extend(ScreenText) }
    let(:pomo) { {} }
    let(:want) { "#{Path::Guard.dir}/open" }
    let(:wrong_msg) do
      "path guard: zsh runs open from /wrong/open, not #{want}"
    end

    after { forget }

    def forget
      return unless ScreenText.instance_variable_defined?(:@gem_path)

      ScreenText.remove_instance_variable(:@gem_path)
    end

    describe 'loading' do
      before { dont_allow(GemSandbox).answers }

      it 'extending the module finds nothing' do
        expect(Object.new.extend(ScreenText)).to be_a(ScreenText)
      end
    end

    describe '.gem_path' do
      context 'with a GEM_PATH answer' do
        before do
          mock(GemSandbox).answers({}) { [%w[HOME /h], %w[GEM_PATH /g]] }
        end

        it 'finds GEM_PATH one time for many calls' do
          expect([ScreenText.gem_path, ScreenText.gem_path]).to eq(%w[/g /g])
        end

        it 'takes the GEM_PATH answer' do
          expect(ScreenText.gem_path).to eq('/g')
        end
      end

      context 'without a GEM_PATH answer' do
        before { mock(GemSandbox).answers({}) { [['HOME', '/h']] } }

        it 'is an empty string' do
          expect(ScreenText.gem_path).to eq('')
        end
      end
    end

    describe '#command_env' do
      before { mock(GemSandbox).answers({}) { [['GEM_PATH', '/g']] } }

      it 'passes the GEM_PATH found' do
        expect(sut.command_env(home: '/h', pomo:)['GEM_PATH']).to eq('/g')
      end

      context 'with a home' do
        let(:env) { sut.command_env(home: '/h', pomo:) }

        it('sets the scratch') do
          expect(env['DUDE_SCRATCH']).to eq('/h/scratch')
        end
      end

      context 'with a pomo env' do
        let(:pomo) { { 'POMO' => '1' } }

        it 'passes the pomo env' do
          expect(sut.command_env(home: '/h', pomo:)['POMO']).to eq('1')
        end
      end
    end

    describe '#unbundled' do
      before { stub(ENV).keys { %w[BUNDLE_PATH RUBYLIB HOME] } }

      it 'clears the bundle and ruby keys' do
        expect(sut.unbundled).to eq('BUNDLE_PATH' => nil, 'RUBYLIB' => nil)
      end
    end

    describe '#capture' do
      let(:home) { '/made/home' }
      let(:env) { sut.command_env(home:, pomo:) }

      before do
        stub(FileUtils).mkdir_p
        mock(GemSandbox).answers({}) { [['GEM_PATH', '/g']] }
        stub(OpenCheck).paths(env, %w[-lic], OpenCheck::NAMES) do
          ['/wrong/open', nil]
        end
        dont_allow(Open3).capture3
      end

      it 'raises before the command starts' do
        expect { sut.capture('touch', home:, pomo:) }.to raise_error(wrong_msg)
      end
    end

    describe '#openers' do
      it 'guards only the own folder' do
        expect(sut.openers).to eq([Path::Guard.dir])
      end
    end

    describe '#guarded' do
      it 'checks the OpenCheck names' do
        expect(sut.guarded).to eq(OpenCheck::NAMES)
      end
    end
  end
end
