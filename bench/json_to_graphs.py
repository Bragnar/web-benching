import json
import sys
import re
import matplotlib
import matplotlib.pyplot as plt
import seaborn as sns
from pathlib import Path

# === SOLUTION AU WARNING : Forcer un backend interactif (avant tout import de pyplot) ===
# Essaie TkAgg (le plus simple et fiable), sinon QtAgg
try:
    matplotlib.use('TkAgg')      # Meilleur pour la plupart des environnements locaux
except:
    try:
        matplotlib.use('Qt5Agg') # Alternative si Tk n'est pas disponible
    except:
        matplotlib.use('QtAgg')  # Pour PyQt6 / Qt6

def load_data():
    """Charge les données depuis un fichier ou stdin"""
    if len(sys.argv) > 1:
        file_path = Path(sys.argv[1])
        if not file_path.exists():
            print(f"Erreur: Le fichier {file_path} n'existe pas.", file=sys.stderr)
            sys.exit(1)
        with open(file_path, 'r', encoding='utf-8') as f:
            return json.load(f)
    else:
        try:
            input_data = sys.stdin.read().strip()
            if not input_data:
                print("Erreur: Aucune donnée reçue sur stdin.", file=sys.stderr)
                sys.exit(1)
            return json.loads(input_data)
        except json.JSONDecodeError as e:
            print(f"Erreur: Données JSON invalides : {e}", file=sys.stderr)
            sys.exit(1)


# ==================== CHARGEMENT DES DONNÉES ====================
data = load_data()

# ==================== PRÉPARATION DES DONNÉES ====================
benchmarks = {}

for bench in data.get("results", []):
    name = bench["name"]
    cpu_percent = []
    avg_cpu = []
    mem_usage_mb = []
    
    for result in bench.get("results", []):
        try:
            cpu_p = float(result["cpu_percent"].strip('%'))
            avg_c = float(result["avg_cpu"].strip('%'))
            
            mem_str = result["mem_usage"].split('/')[0].strip()
            mem_mb = float(re.sub(r'[^\d.]', '', mem_str))
            
            cpu_percent.append(cpu_p)
            avg_cpu.append(avg_c)
            mem_usage_mb.append(mem_mb)
        except Exception:
            continue  # ignore les lignes mal formées
    
    if cpu_percent:
        benchmarks[name] = {
            "cpu_percent": cpu_percent,
            "avg_cpu": avg_cpu,
            "mem_usage_mb": mem_usage_mb
        }

if not benchmarks:
    print("Erreur: Aucune donnée valide trouvée.", file=sys.stderr)
    sys.exit(1)

# ==================== CONFIGURATION VISUELLE ====================
sns.set_style("whitegrid")
plt.rcParams['figure.figsize'] = (14, 10)
colors = sns.color_palette("tab10", len(benchmarks))

# ==================== FONCTION DE PLOT ====================
def plot_metric(data_key, ylabel, title):
    plt.figure()
    
    for i, (bench_name, values) in enumerate(benchmarks.items()):
        x = list(range(1, len(values[data_key]) + 1))
        plt.plot(x, values[data_key], 
                 marker='x', linewidth=1.5, markersize=5,
                 label=bench_name, color=colors[i])
    
    plt.title(title, fontsize=16, fontweight='bold', pad=20)
    plt.xlabel("Numéro de mesure", fontsize=12)
    plt.ylabel(ylabel, fontsize=12)
    plt.legend(title="Benchmarks", bbox_to_anchor=(1.05, 1), loc='upper left')
    plt.grid(True, alpha=0.4)
    plt.tight_layout()
    plt.show()


# ==================== AFFICHAGE DES GRAPHES ====================

plot_metric("cpu_percent", "CPU Usage (%)", 
            "CPU Percent - Comparaison des benchmarks\n(plus bas = mieux)")

plot_metric("avg_cpu", "Average CPU (%)", 
            "Average CPU - Comparaison des benchmarks\n(plus bas = mieux)")

plot_metric("mem_usage_mb", "Mémoire utilisée (MB)", 
            "Memory Usage - Comparaison des benchmarks\n(plus bas = mieux)")

print(f"✅ {len(benchmarks)} benchmarks affichés avec succès !")