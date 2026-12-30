from pathlib import Path
import pandas as pd
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = Path("results/clonality")
FIG = Path("figures")
FIG.mkdir(exist_ok=True)

# Load and merge mutation data
results = pd.read_csv(OUT / "AD2881_pyclone_results.tsv", sep="\t")
counts = pd.read_csv(OUT / "AD2881_pyclone_input.tsv", sep="\t")
data = results.merge(counts, on=["mutation_id", "sample_id"],
                     validate="one_to_one")
assert len(data) == len(results) == len(counts)

data["VAF"] = data.alt_counts / (data.ref_counts + data.alt_counts)

# Summarize mutation clusters
summary = data.groupby("cluster_id").agg(
    SNVs=("mutation_id", "count"),
    CCF=("cellular_prevalence", "first"),
    SD=("cellular_prevalence_std", "first"),
    Mean_probability=("cluster_assignment_prob", "mean"),
    Min_probability=("cluster_assignment_prob", "min"),
    Max_probability=("cluster_assignment_prob", "max")
)
summary.to_csv(OUT / "AD2881_cluster_summary.tsv", sep="\t")
print(summary)

fig, ax = plt.subplots(1, 3, figsize=(14, 4.5))

# A - VAF distribution
ax[0].hist(data.VAF, bins=40, color="steelblue", edgecolor="white")
ax[0].axvline(0.15, color="red", ls="--", label="Expected clonal VAF")
ax[0].set(xlabel="Variant allele frequency", ylabel="Number of SNVs",
          title="A. Observed VAF distribution")
ax[0].legend(fontsize=8)

# B - Cellular prevalence
ax[1].errorbar(summary.index.astype(str), summary.CCF,
               yerr=summary.SD, fmt="o", color="steelblue", capsize=5,
               markersize=8)
ax[1].axhline(1, color="red", ls="--")
ax[1].set(xlabel="Mutation cluster", ylabel="Cancer cell fraction",
          ylim=(0, 1.05), title="B. Cellular prevalence")

# C - Cluster assignment probability
ax[2].hist(data.cluster_assignment_prob, bins=30,
           color="steelblue", edgecolor="white")
ax[2].axvline(data.cluster_assignment_prob.mean(), color="red",
              ls="--", label="Mean probability")
ax[2].set(xlabel="Cluster assignment probability", ylabel="Number of SNVs",
          title="C. Assignment confidence")
ax[2].legend(fontsize=8)

plt.tight_layout()
for ext in ["pdf", "png"]:
    fig.savefig(FIG / f"AD2881_clonality.{ext}", dpi=300,
                bbox_inches="tight")
plt.close()