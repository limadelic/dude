require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/rename'

module Dude
  module Local
    module Section
      describe Rename do
        let(:sut) { described_class.new(home, moved, names) }
        let(:moved) { target }
        let(:target) { '/fixture/fig/.claude/silos/wren' }
        let(:home) { '/fixture/fig/.claude/silos/otter' }
        let(:names) do
          {
            'fig.otter' => 'fig.wren',
            'fig.otter ⑂ dew' => 'fig.wren ⑂ dew',
            'fig.otter ⑂ ox' => 'fig.wren ⑂ ox'
          }
        end
        let(:locale) { Encoding.find('UTF-8') }
        let(:aliases) { {} }
        let(:disk) { { locals_path => locals } }
        let(:written) do
          sut.call
          disk
        end
        let(:locals_path) { "#{home}/CLAUDE.local.md" }
        let(:locals) do
          "# Locals\n\n- fig.otter ⑂ dew: #{home}/dew.md\n" \
      "- fig.otter ⑂ ox: #{home}x/dew.md\n- plum: /fixture/plum.md\n" \
      "\n# Notes\n- fig.otter: #{home}/x.md\n"
        end
        let(:locals_want) do
          "# Locals\n\n- fig.wren ⑂ dew: #{target}/dew.md\n" \
      "- fig.wren ⑂ ox: #{home}x/dew.md\n- plum: /fixture/plum.md\n" \
      "\n# Notes\n- fig.otter: #{home}/x.md\n"
        end
        let(:locals_out) { written[locals_path] }

        before do
          store(Files)
        end

        def store(fs)
          stub(fs).exist? { |path| disk.key?(path) }
          stub(fs).read { |path, opts = {}| decode(path, opts) }
          stub(fs).write { |path, text| disk[path] = text }
          links(fs)
        end

        def links(fs)
          stub(fs).identical? do |dir, folder|
            aliases.fetch(dir, dir) == folder
          end
        end

        def decode(path, opts)
          disk.fetch(path) { raise Files::Gone }.dup.force_encoding(
            opts.fetch(:encoding, locale)
          )
        end

        describe 'call' do
          it('renames the Locals rows') do
            expect(locals_out).to eq(locals_want)
          end

          context 'when the Locals heading has two hashes' do
            let(:locals) do
              "## Locals\n\n- fig.otter ⑂ dew: #{home}/dew.md\n"
            end
            let(:locals_want) do
              "## Locals\n\n- fig.wren ⑂ dew: #{target}/dew.md\n"
            end

            it('renames the rows under it') do
              expect(locals_out).to eq(locals_want)
            end
          end

          context 'with a row that reaches the home through a symlink' do
            let(:aliases) { { '/fixture/alias/otter' => home } }
            let(:locals) do
              "# Locals\n\n- fig.otter ⑂ dew: /fixture/alias/otter/dew.md\n"
            end
            let(:locals_want) do
              "# Locals\n\n- fig.wren ⑂ dew: #{target}/dew.md\n"
            end

            it('moves the row path') { expect(locals_out).to eq(locals_want) }
          end

          context 'with a prose row named like a renamed fork' do
            let(:aliases) { { '.' => home } }
            let(:locals) do
              "# Locals\n\n- dew: Get dew working first.\n" \
        "- fig.otter ⑂ dew: #{home}/dew.md\n"
            end
            let(:locals_want) do
              "# Locals\n\n- dew: Get dew working first.\n" \
        "- fig.wren ⑂ dew: #{target}/dew.md\n"
            end

            it('keeps the prose row') do
              expect(locals_out).to eq(locals_want)
            end
          end

          context 'with a row under a symlink that is not the home' do
            let(:locals) do
              "# Locals\n\n- fig.otter ⑂ dew: /fixture/other/dew.md\n"
            end
            let(:locals_want) do
              "# Locals\n\n- fig.wren ⑂ dew: /fixture/other/dew.md\n"
            end

            it('keeps the row path') { expect(locals_out).to eq(locals_want) }
          end

          context 'with a plain rename and a fork renamed under it' do
            let(:names) do
              { 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' }
            end
            let(:locals) do
              "# Locals\n\n- dew: /fixture/dew.md\n" \
        "- otter ⑂ dew: /fixture/dew.md\n- otter: /fixture/otter.md\n"
            end
            let(:locals_want) do
              "# Locals\n\n- dew: /fixture/dew.md\n" \
        "- wren ⑂ dew: /fixture/dew.md\n- wren: /fixture/otter.md\n"
            end

            it('keeps short, renames fork') do
              expect(locals_out).to eq(locals_want)
            end
          end

          context 'with a C locale' do
            let(:locale) { Encoding.find('BINARY') }

            before do
              mock(Files).read(locals_path, encoding: 'UTF-8') { locals }
            end

            it('reads Locals as UTF-8') do
              expect(locals_out).to eq(locals_want)
            end
          end

          context 'under a parent that is not silos' do
            let(:home) { '/fixture/fig/otter' }
            let(:target) { home }
            let(:moved) { nil }

            it('renames rows, keeps paths') do
              expect(locals_out).to eq(locals_want)
            end
          end

          context 'without a local file' do
            let(:disk) { {} }

            it('writes nothing') { expect(written).to eq({}) }
          end

          context 'with a short fork name renamed to another fork' do
            let(:moved) { nil }
            let(:names) { { 'otter ⑂ dew' => 'otter ⑂ fig' } }
            let(:locals) { "# Locals\n\n- dew: /fixture/dew.md\n" }
            let(:locals_want) { "# Locals\n\n- fig: /fixture/dew.md\n" }

            it('renames the short row') do
              expect(locals_out).to eq(locals_want)
            end

            context 'with the full fork row' do
              let(:locals) { "# Locals\n\n- otter ⑂ dew: /fixture/dew.md\n" }
              let(:locals_want) do
                "# Locals\n\n- otter ⑂ fig: /fixture/dew.md\n"
              end

              it('renames the full row') do
                expect(locals_out).to eq(locals_want)
              end
            end
          end

          context 'with a short fork name renamed to a plain name' do
            let(:moved) { nil }
            let(:names) { { 'otter ⑂ dew' => 'plum' } }
            let(:locals) do
              "# Locals\n\n- dew: /fixture/dew.md\n" \
                "- otter ⑂ dew: /fixture/dew.md\n"
            end
            let(:locals_want) do
              "# Locals\n\n- plum: /fixture/dew.md\n- plum: /fixture/dew.md\n"
            end

            it('renames both rows') { expect(locals_out).to eq(locals_want) }
          end
        end
      end
    end
  end
end
