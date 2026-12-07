;; Fennel bindings for dseams. (local dseams (require :dseams.fnl))
;; or (require :dseams-fnl) after the library is on fennel.path.

(local impl (require :dseams))

(fn has-chemfiles []
  (impl.has_chemfiles))

(fn has-readcon []
  (impl.has_readcon))

(fn read [path opts]
  (impl.read path opts))

(fn neighbors [cloud opts]
  (impl.neighbors cloud opts))

(fn neighbors-pair [cloud opts]
  (impl.neighbors_pair cloud opts))

(fn cn [cloud opts]
  (impl.cn cloud opts))

(fn rdf [cloud opts]
  (impl.rdf cloud opts))

(fn running-cn [cloud opts]
  (impl.running_cn cloud opts))

(fn knn [cloud opts]
  (impl.knn cloud opts))

(fn chill-plus [cloud opts]
  (impl.chill_plus cloud opts))

(fn chill [cloud opts]
  (impl.chill cloud opts))

(fn cages [cloud opts]
  (impl.cages cloud opts))

(fn cages-by-signature [cloud spec opts]
  (impl.cages_by_signature cloud spec opts))

(fn fingerprint [rows opts]
  (impl.fingerprint rows opts))

(fn topology-library [rows label opts]
  (impl.topology_library rows label opts))

(fn classify-topology [rows library opts]
  (impl.classify_topology rows library opts))

(fn guest-occupancy [cloud cages guests opts]
  (impl.guest_occupancy cloud cages guests opts))

(fn ion-environment [cloud ice ions opts]
  (impl.ion_environment cloud ice ions opts))

(fn shell-ring-census [rings shell opts]
  (impl.shell_ring_census rings shell opts))

(fn hbonds [cloud opts]
  (impl.hbonds cloud opts))

(fn directed-hbonds [cloud opts]
  (impl.directed_hbonds cloud opts))

(fn hbond-lifetime [opts]
  (impl.hbond_lifetime opts))

(fn voronoi [cloud opts]
  (impl.voronoi cloud opts))

(fn density [cloud opts]
  (impl.density cloud opts))

(fn site-table [spec]
  (impl.site_table spec))

(fn pairs [cloud opts]
  (impl.pairs cloud opts))

(fn domain [cloud opts]
  (impl.domain cloud opts))

{:has-chemfiles has-chemfiles
 :has-readcon has-readcon
 :read read
 :neighbors neighbors
 :neighbors-pair neighbors-pair
 :cn cn
 :rdf rdf
 :running-cn running-cn
 :knn knn
 :chill-plus chill-plus
 :chill chill
 :cages cages
 :cages-by-signature cages-by-signature
 :fingerprint fingerprint
 :topology-library topology-library
 :classify-topology classify-topology
 :guest-occupancy guest-occupancy
 :ion-environment ion-environment
 :shell-ring-census shell-ring-census
 :hbonds hbonds
 :directed-hbonds directed-hbonds
 :hbond-lifetime hbond-lifetime
 :voronoi voronoi
 :density density
 :site-table site-table
 :pairs pairs
 :domain domain
 :core impl.core}
