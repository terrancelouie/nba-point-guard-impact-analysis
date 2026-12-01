"""Plot SQL-computed results. Requires matplotlib."""
import sqlite3
from pathlib import Path
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent
with sqlite3.connect(ROOT / 'nba_impact.sqlite') as con:
    scores = [r[0] for r in con.execute('SELECT impact_score FROM impact_scores')]
    top = con.execute('SELECT player, season, impact_score, first_team FROM impact_with_awards ORDER BY overall_rank, player, season LIMIT 10').fetchall()

plt.figure(figsize=(8, 5))
plt.hist(scores, bins=[i/10 for i in range(11)], edgecolor='white')
plt.xlabel('Season-normalized impact score')
plt.ylabel('Player-season records')
plt.title('Impact score distribution | 150 player-seasons')
plt.tight_layout()
plt.savefig(ROOT / 'impact_distribution.png', dpi=180)
plt.close()

fig, ax = plt.subplots(figsize=(9, 6))
top = top[::-1]
ax.barh([f'{p} ({y})' for p,y,s,a in top], [s for p,y,s,a in top])
for i, (p,y,s,a) in enumerate(top):
    ax.text(s+0.009, i, f'{s:.3f}' + (' *' if a else ''), va='center', fontsize=9)
ax.set(xlim=(0, 1.15), xlabel='Season-normalized impact score', title='Top 10 player-seasons | * All-NBA First Team')
fig.tight_layout()
fig.savefig(ROOT / 'top_ten.png', dpi=180)
plt.close(fig)
