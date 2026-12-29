require_relative '../../dom/branch'
require_relative '../parentage'

module Dude
  module Dudes
    module Lists
      class Predicates
        Branch = Dom::Branch

        def initialize(roster, dons, parentage)
          @roster = roster
          @dons = dons
          @parentage = parentage
        end

        def call(type: nil, forks: false, dom: nil, dudes: [], globs: [],
          fork_globs: [], sets: [], named: nil, groups: [])
          [
            *words(type, forks, dom, dudes, named, groups),
            *globs.map { |glob| of_glob(glob) },
            *fork_globs.map { |glob| of_groups([glob]) },
            *sets.map { |set| of_set(set) }
          ]
        end

        def of_dom(dom)
          ->(_name, owner) { owner == dom }
        end

        def of_live(rows)
          ->(name, _owner) { !@dons.gone?(@roster, name, rows) }
        end

        private

        def words(type, forks, dom, dudes, named, groups)
          [
            (of_kind(type) if type),
            (of_forks if forks),
            (of_dudes(dudes, forks) unless dudes.empty?),
            (of_groups(groups) unless groups.empty?),
            (of_name(named, forks) if named),
            (of_family(dom, groups) if dom)
          ].compact
        end

        def of_family(dom, groups)
          lambda do |_name, owner|
            owner == dom || of_branch(owner.to_s, dom, groups)
          end
        end

        def of_branch(owner, dom, groups)
          Branch.parent(owner) == dom &&
            groups.any? { |group| Branch.fork_named?(owner, group) }
        end

        def of_groups(groups)
          lambda do |name, _owner|
            groups.any? { |group| @parentage.fork_named?(name, group) }
          end
        end

        def of_kind(type)
          ->(name, _owner) { @parentage.kind(name) == type }
        end

        def of_forks
          ->(name, _owner) { @parentage.fork?(name) }
        end

        def of_dudes(dudes, forks)
          lambda do |name, _owner|
            dudes.include?(name) ||
              forks && dudes.any? { |dude| @parentage.named?(name, dude, true) }
          end
        end

        def of_name(named, forks)
          ->(name, _owner) { @parentage.named?(name, named, forks) }
        end

        def of_glob(glob)
          ->(name, _owner) { File.fnmatch(glob, name) }
        end

        def of_set(set)
          ->(name, _owner) { set.include?(name) }
        end
      end
    end
  end
end
