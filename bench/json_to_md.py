import json
import sys

# Charger le JSON depuis un fichier ou depuis stdin
if len(sys.argv) > 1:
    with open(sys.argv[1], 'r', encoding='utf-8') as f:
        data = json.load(f)
else:
    data = json.load(sys.stdin)

results = data.get("results", [])

if not results:
    print("Aucun résultat trouvé.")
    sys.exit(1)

# Colonnes à afficher
columns = ["Name", "CPU %", "Avg CPU", "Memory Usage", "Memory %", "Net I/O", "PIDs"]

# En-tête de la table Markdown
print("| " + " | ".join(columns) + " |")
print("| " + " | ".join(["---"] * len(columns)) + " |")

# Lignes des données
for item in results:
    name = item.get("name", "-")
    cpu = item.get("cpu_percent", "-")
    avg_cpu = item.get("avg_cpu", "-")
    mem = item.get("mem_usage", "-")
    mem_percent = item.get("mem_percent", "-")
    net = item.get("net_io", "-")
    pids = item.get("pids", "-")

    print(f"| {name} | {cpu} | {avg_cpu} | {mem} | {mem_percent} | {net} | {pids} |")

