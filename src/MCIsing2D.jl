module MCIsing2D

export IsingSystem,
       init_ising_system,
       energy,
       total_magnetization,
       mean_magnetization,
       metropolis_step!

# イジング系の状態とパラメータをまとめた構造体
struct IsingSystem
    spins::Matrix{Int}
    L::Int
    beta::Float64
    J::Float64
end

# 初期状態を生成する関数（L×L，スピンは ±1 の乱数）
function init_ising_state(L::Int)
    spins = Matrix{Int}(undef, L, L)
    for i in 1:L, j in 1:L
        spins[i, j] = rand() < 0.5 ? 1 : -1
    end
    return spins
end

# IsingSystem 全体を初期化するための関数
function init_ising_system(L::Int; beta::Real = 0.5, J::Real = 1.0)
    spins = init_ising_state(L)
    return IsingSystem(spins, L, float(beta), float(J))
end

# 全磁化 M（spins ベースの helper）
function total_magnetization(spins::AbstractMatrix{<:Integer})
    return sum(spins)
end

# IsingSystem 版の全磁化
function total_magnetization(sys::IsingSystem)
    return total_magnetization(sys.spins)
end

# 平均磁化 m = M / N（spins ベースの helper）
function mean_magnetization(spins::AbstractMatrix{<:Integer})
    M = total_magnetization(spins)
    N = prod(size(spins))
    return M / N
end

# IsingSystem 版の平均磁化
function mean_magnetization(sys::IsingSystem)
    return mean_magnetization(sys.spins)
end

# エネルギー E（J=1, 周期境界条件）（spins ベースの helper）
function energy(spins::AbstractMatrix{<:Integer}; J::Real = 1.0)
    Lx, Ly = size(spins)
    E = 0.0
    for i in 1:Lx, j in 1:Ly
        s = spins[i, j]
        ip = (i % Lx) + 1
        jp = (j % Ly) + 1
        s_right = spins[i, jp]
        s_down  = spins[ip, j]
        E -= J * s * (s_right + s_down)
    end
    return E
end

# IsingSystem 版のエネルギー計算
function energy(sys::IsingSystem)
    return energy(sys.spins; J=sys.J)
end

# (i, j) のスピンを反転したときのエネルギー差 ΔE（spins ベース helper）
function delta_energy_if_flip(spins::AbstractMatrix{<:Integer}, i::Int, j::Int; J::Real = 1.0)
    Lx, Ly = size(spins)
    s = spins[i, j]

    i_up    = mod1(i - 1, Lx)
    i_down  = mod1(i + 1, Lx)
    j_left  = mod1(j - 1, Ly)
    j_right = mod1(j + 1, Ly)

    neighbor_sum = spins[i_up, j] + spins[i_down, j] + spins[i, j_left] + spins[i, j_right]
    return 2.0 * J * s * neighbor_sum
end

# IsingSystem 版の ΔE helper
function delta_energy_if_flip(sys::IsingSystem, i::Int, j::Int)
    return delta_energy_if_flip(sys.spins, i, j; J=sys.J)
end

"""
1 サイト分のメトロポリス更新（IsingSystem 版，内部 helper）
"""
function metropolis_update_site!(sys::IsingSystem)
    L = sys.L
    i = rand(1:L)
    j = rand(1:L)

    dE = delta_energy_if_flip(sys, i, j)

    if dE <= 0 || rand() < exp(-sys.beta * dE)
        sys.spins[i, j] *= -1
    end

    return nothing
end

"""
1 Monte Carlo step (1 MCS) を実行する（公開 API）。
L×L サイトを平均して 1 回ずつ更新するつもりで，L^2 回の
metropolis_update_site! を呼ぶ。
"""
function metropolis_step!(sys::IsingSystem)
    n_sites = sys.L * sys.L
    for _ in 1:n_sites
        metropolis_update_site!(sys)
    end
    return nothing
end

end # module MCIsing2D
