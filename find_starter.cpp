// Search for a starter under six disjoint 8-cycles and seven fixed points.
// Internal labels are zero-based. Only the 48 moving players swap seats.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <random>
using namespace std;

constexpr int N = 55, M = 48;
mt19937 rng(42);
int key[N][N], occ[4096], player[N], lo[N], hi[N], seats[M], score;

void setup() {
    for (int x = 0; x < N; x++) for (int y = 0; y < N; y++) {
        int u = min(x,y), v = max(x,y);
        // For a fixed point retain its full label and ignore the offset.
        int d = v >= M ? 0 : (v-u)%8;
        if (u/8 == v/8) d = min(d,8-d);
        key[x][y] = (u/8*N + (v >= M ? v : v/8))*8 + d;
    }
    int k = 0, p = 0;
    for (int t = 0; t < 10; t++) {
        int size = t < 5 ? 6 : 5;
        for (int j = k; j < k+size; j++) {
            lo[j] = k;
            hi[j] = k+size;
            if (j == k && t < 7) player[j] = M+t;
            else seats[p++] = j;
        }
        k += size;
    }
}

void restart() {
    for (int i = 0; i < M; i++) player[seats[i]] = i;
    for (int i = M-1; i > 0; --i) swap(player[seats[i]], player[seats[rng()%(i+1)]]);
    fill_n(occ,4096,0);
    score = 0;
    // Antipodal pairs recur after four shifts. Reserve their keys.
    for (int g = 0; g < 6; g++) occ[key[8*g][8*g+4]] = 1;
    for (int i = 0; i < N; i++)
        for (int j = lo[i]; j < i; j++)
            score += occ[key[player[i]][player[j]]]++ > 0;
}

// Score is the number of excess occurrences of pair keys.
void edit(int i, int sign) {
    for (int j = lo[i]; j < hi[i]; j++) if (j != i) {
        int &n = occ[key[player[i]][player[j]]];
        if (sign < 0) score -= --n > 0;
        else score += n++ > 0;
    }
}

void change(int i, int j) {
    edit(i,-1);
    edit(j,-1);
    swap(player[i],player[j]);
    edit(i,1);
    edit(j,1);
}

bool conflict(int i) {
    for (int z = lo[i]; z < hi[i]; z++)
        if (z != i && occ[key[player[i]][player[z]]] > 1) return true;
    return false;
}

// Cheap estimate for move selection. change() handles collisions among
// newly inserted pairs exactly before a move can be accepted.
int estimate(int i, int x) {
    int n = 0;
    for (int z = lo[i]; z < hi[i]; z++)
        if (z != i) n += occ[key[x][player[z]]] > 0;
    return n;
}

int partner(int i) {
    int best = 999, ties = 0, j = i;
    edit(i,-1);
    for (int b : seats) if (lo[i] != lo[b]) {
        edit(b,-1);
        int cost = score + estimate(i,player[b]) + estimate(b,player[i]);
        edit(b,1);
        if (cost < best) {ties = 0; best = cost;}
        if (cost == best && rng() % (++ties) == 0) j = b;
    }
    edit(i,1);
    return j;
}

int main() {
    setup();
    for (int rep = 0; rep < 200; rep++) {
        restart();
        int it = 0;
        while (score && it < 100000) {
            double temperature = .52 - .35*it/100000.;
            it++;
            int i = seats[rng()%M];
            int j = seats[rng()%M];
            if (rng()%10) {
                for (int q = 0; q < M; q++) {
                    i = seats[(q+j)%M];
                    if (conflict(i)) break;
                }
                j = partner(i);
            }
            if (lo[i] == lo[j]) continue;
            int old = score;
            change(i,j);
            if (score > old && rng() > 4294967296.*exp((old-score)/temperature))
                change(i,j);
        }
        if (!score) {
            fprintf(stderr,"success: run %d, step %d\n",rep+1,it);
            for (int v = 0; v < N; v++)
                printf("%d%c",player[v]+1,v+1 == hi[v] ? '\n' : ' ');
            return 0;
        }
    }
    fprintf(stderr,"search budget exhausted\n");
    return 1;
}
