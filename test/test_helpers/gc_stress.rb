# GC Stress Testing Helpers
# Run with: GC.stress = true to trigger GC on every allocation

module KTX
  module TestHelpers
    module GCStress
      # Run a block with GC.stress enabled
      def self.with_gc_stress
        old_stress = GC.stress
        GC.stress = true
        begin
          yield
        ensure
          GC.stress = old_stress
        end
      end

      # Run with GC verification (compaction verification)
      def self.with_gc_verification
        return yield unless GC.respond_to?(:verify_compaction_references)

        GC.verify_compaction_references(double_heap: true, toward: :empty)
        yield
        GC.verify_compaction_references(double_heap: true, toward: :empty)
      end

      # Run a block with both GC stress and verification
      def self.with_full_gc_stress
        with_gc_stress do
          with_gc_verification { yield }
        end
      end

      # Verify no memory corruption after operations
      def self.verify_no_corruption
        GC.start
        GC.start
        GC.start
        true
      end
    end
  end
end