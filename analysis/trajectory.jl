#!/usr/bin/env julia

# 固定 beta で時間発展させて，m(t)^2, E(t) を CSV に保存するサンプルスクリプト
# 出力 CSV は列 (step, m2, E) を持つ。

using CSV
using DataFrames

include("../src/MCIsing2D.jl")
using .MCIsing2D

# パラメータを対話的に入力する
print("格子サイズ L を入力してください（例: 32）: ")
L = parse(Int, readline())

print("逆温度 beta を入力してください（例: 0.5）: ")
beta = parse(Float64, readline())

print("結合定数 J を入力してください（例: 1.0）: ")
J = parse(Float64, readline())

print("ステップ数 n_steps を入力してください（例: 10000）: ")
n_steps = parse(Int, readline())

println("trajectory.jl: L = $L, beta = $beta, J = $J で m(t)^2, E(t) を記録します。")

sys = init_ising_system(L; beta=beta, J=J)
N = L * L

rows = DataFrame(step=Int[], m2=Float64[], E=Float64[])

for step in 1:n_steps
    metropolis_step!(sys)
    M = total_magnetization(sys)
    m = M / N
    E = energy(sys)
    push!(rows, (step, m^2, E))
end

outpath = joinpath(@__DIR__, "trajectory_beta_$(beta).csv")
println("結果を ", outpath, " に書き出します。")
CSV.write(outpath, rows)
