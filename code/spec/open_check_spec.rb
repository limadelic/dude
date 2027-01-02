module Spec
  RSpec.describe OpenCheck do
    let(:dirs) { ['/false', '/scenario'] }
    let(:only) { ['/false'] }
    let(:both) { 'not /false/open or /scenario/open' }
    let(:false_only) { 'not /false/open' }

    def pass(path, allowed = dirs)
      OpenCheck.check(allowed, File.basename(path), path)
    end

    def refuse(path, want = both, allowed = dirs)
      msg = "path guard: zsh runs open from #{path || 'nothing'}, #{want}"
      expect { OpenCheck.check(allowed, 'open', path) }.to raise_error(msg)
    end

    it('accepts the false bin') { expect(pass('/false/open')).to eq nil }

    it('accepts scenario bin') { expect(pass('/scenario/xdg-open')).to eq nil }

    it('refuses the real open') { refuse(%w[/usr/bin open].join('/')) }

    it('refuses a folder outside') { refuse('/other/open') }

    it('refuses the scenario bin') do
      refuse('/scenario/open', false_only, only)
    end

    it('refuses no opener') { refuse(nil) }

    describe '.run' do
      let(:env) { { 'PATH' => '/false' } }
      let(:flags) { ['-l'] }
      let(:probe) { 'command -v open xdg-open' }
      let(:found) { "/false/open\n/scenario/xdg-open\n" }
      let(:pairs) do
        [['open', '/false/open'], ['xdg-open', '/scenario/xdg-open']]
      end

      def go = OpenCheck.run(dirs, env, flags)

      before do
        mock(Zsh).capture(env, anything, probe, flags:) { [found] }
      end

      it('pairs each default name with its path') { expect(go).to eq pairs }

      context 'when zsh finds a path outside' do
        let(:found) { "/other/open\n" }
        let(:msg) do
          'path guard: zsh runs open from /other/open, ' \
            'not /false/open or /scenario/open'
        end

        it('refuses it') { expect { go }.to raise_error(msg) }
      end

      context 'when zsh finds no xdg-open' do
        let(:found) { "/false/open\n" }
        let(:msg) do
          'path guard: zsh runs xdg-open from nothing, ' \
            'not /false/xdg-open or /scenario/xdg-open'
        end

        it('refuses it') { expect { go }.to raise_error(msg) }
      end
    end
  end
end
