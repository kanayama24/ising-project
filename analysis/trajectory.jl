#!/usr/bin/env julia

# 固定 β で時間発展させて，M(t), E(t) を CSV に保存するサンプルスクリプト

using CSV
using DataFrames

include("../src/MCIsing2D.jl")
using .MCIsing2D

# パラメータを対話的に入力する
print("格子サイズ L を入力してください（例: 32）: ")
L = parse(Int, readline())

print("逆温度 β を入力してください（例: 0.5）: ")
β = parse(Float64, readline())

print("結合定数 J を入力してください（例: 1.0）: ")
J = parse(Float64, readline())

print("ステップ数 n_steps を入力してください（例: 10000）: ")
n_steps = parse(Int, readline())

println("trajectory.jl: L = $L, β = $β, J = $J で M(t), E(t) を記録します。")

sys = init_ising_system(L; β=β, J=J)

rows = DataFrame(step=Int[], M=Float64[], E=Float64[])

for step in 1:n_steps
    metropolis_step!(sys)
    M = total_magnetization(sys)
    E = energy(sys)
    push!(rows, (step, M, E))
end

outpath = joinpath(@__DIR__, "trajectory_beta_$(β).csv")
println("結果を ", outpath, " に書き出します。")
CSV.write(outpath, rows)
