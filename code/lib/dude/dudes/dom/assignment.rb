require_relative '../../env'
require_relative '../../files'
require_relative 'jobs/place'
require_relative '../parentage'

module Dude
  module Dudes
    module Dom
      class Assignment
        DomPlace = Dudes::Dom::Jobs::Place
        MARK = Parentage::MARK

        def initialize(doms)
          @doms = doms
        end

        def dom_of(row)
          named(row) || placed(row)
        end

        private

        def named(row)
          base = row['name'].to_s.split(MARK).first.to_s
          found = @doms.find do |dom|
            base == dom['name'] || base.start_with?("#{dom['name']}.")
          end
          found&.dig('name')
        end

        def placed(row)
          cwd = real(row['cwd'].to_s)
          held = @doms.select { |dom| dom['path'] && held_by(dom, cwd).any? }
          held.max_by { |dom| held_by(dom, cwd).map(&:size).max }&.dig('name')
        end

        def held_by(dom, cwd)
          folders(dom).select { |folder| holds?(folder, cwd) }
        end

        def folders(dom)
          [real(dom['path']), label(dom)].compact.uniq
        end

        def label(dom)
          real(Env.expand(dom['label'])) if dom['label']
        end

        def holds?(path, cwd) = DomPlace.inside?(cwd, path)

        def real(path)
          Files.realpath(path)
        rescue SystemCallError
          path
        end
      end
    end
  end
end
