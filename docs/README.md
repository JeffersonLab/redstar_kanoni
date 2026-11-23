# Redstar / Chroma development documentation

- [Redstar primer: continuum operators to numerical correlators](redstar-primer.md)
- [Summary of redstar/chroma code devel](development-summary.md)
- [Regression status and coverage](regressions.md)
- [Fused remapping dcccd10: full canonical/datalib native regressions](wick-fused-native-regressions.md)
- [Optimized Redstar 6d80a78: full canonical/datalib native regressions](wick-native-regressions.md)
- [Standalone run_chroma saved-field workflow](run-chroma.md)
- [run_chroma devel validation and evidence](run-chroma-validation.md)
- [run_chroma MPI parscalar validation](run-chroma-mpi-validation.md)
- [Kanoni bin-directory, output-layout and data cleanup validation](kanoni-cleanup-validation.md)
- [Historical datalib extraction design and phase gates](datalib-extraction-plan.md)
- [Historical datalib dependency inventory](datalib-dependency-inventory.json)
- [Historical serial, graph and storage checkpoints](datalib-serial-checkpoint.md)
- [ARB merge build and targeted regression validation](arb-merge-validation.md)
- [Merged devel full native-double NPT/CORR regression](arb-native-regressions.md)
- [Historical Eloy-based no_1pt clean build and validation](no1pt-clean-build.md)
- [Earlier retained-binary no_1pt full native-double regression](no1pt-native-regressions.md)
- [Disconnected DISCO loops and nuc_nuc_3pt validation](disconnected-loops.md)
- [Regression timings and stored-propagator usage](regression-timings.md)
- [Three-point comparison investigation](three-point-comparison.md)
- [Native-double generation inputs and dataset notes](../chroma_inputs/README.md)
- [Split contraction workflow](../regressions/CONTRACTIONS.md)

The regression baseline is devel. no_1pt is experimental and has separate checks
and graph-format requirements. Start with the primer for the complete pipeline;
the other guides record detailed interfaces and validation evidence.
