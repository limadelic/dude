module Spec
  module Path
    describe Scan do
      let(:sys) { '/usr/bin' }
      let(:open_line) { File.join(sys, 'open') }
      let(:xdg_line) { File.join(sys, 'xdg-open') }
      let(:root) { "/fake/#{rand}/root" }
      let(:act) { Scan.hits(root) }

      def stub_tree(body, dir = 'lib')
        %w[lib bin spec features].each do |name|
          found = name == dir ? ["#{root}/#{dir}/run.rb"] : []
          stub(Host).files("#{root}/#{name}") { found }
        end
        stub(Host).binread("#{root}/#{dir}/run.rb") { body }
      end

      context 'when a file has a full path to open' do
        before { stub_tree("#{open_line}\n") }

        it('lists it') do
          expect(act).to eq(["#{root}/lib/run.rb: #{open_line}"])
        end
      end

      context 'when a file has a full path to xdg-open' do
        before { stub_tree("#{xdg_line}\n") }

        it('lists it') do
          expect(act).to eq(["#{root}/lib/run.rb: #{xdg_line}"])
        end
      end

      context 'when a features file has a full path to open' do
        let(:hit) { "#{root}/features/run.rb: #{open_line}" }

        before { stub_tree("#{open_line}\n", 'features') }

        it('lists it') { expect(act).to eq([hit]) }
      end

      context 'when no file has a full path' do
        before { stub_tree("system('open', url)\n") }

        it('finds none') { expect(act).to eq([]) }
      end

      context 'when a file names a path that only starts like open' do
        before { stub_tree("#{open_line}ed\n") }

        it('finds none') { expect(act).to eq([]) }
      end

      %w[bin spec].each do |dir|
        context "when a #{dir} file has a full path to open" do
          let(:hit) { "#{root}/#{dir}/run.rb: #{open_line}" }

          before { stub_tree("#{open_line}\n", dir) }

          it('lists it') { expect(act).to eq([hit]) }
        end
      end

      %w[
        /usr/sbin /usr/local/bin /opt/homebrew/bin /x/.local/bin
      ].each do |dir|
        context "when a file has a full path in #{dir}" do
          let(:hit) { "#{root}/lib/run.rb: #{dir}/open" }

          before { stub_tree("#{dir}/open\n") }

          it('lists it') { expect(act).to eq([hit]) }
        end
      end

      %w[claude security].each do |name|
        context "when a file has a full path to #{name}" do
          let(:hit) { "#{root}/lib/run.rb: #{sys}/#{name}" }

          before { stub_tree("#{sys}/#{name}\n") }

          it('lists it') { expect(act).to eq([hit]) }
        end
      end
    end
  end
end
