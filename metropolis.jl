#!/usr/bin/env julia

using ArgParse
include("MCIsing2D.jl")
using .MCIsing2D

# 2次元イジングモデルのメトロポリス更新を実行するサンプルスクリプト

if abspath(PROGRAM_FILE) == @__FILE__
    s = ArgParseSettings()

    @add_arg_table! s begin
        "--L"
            help = "格子サイズ（L×L）"
            arg_type = Int
            default = 16
        "--beta"
            help = "逆温度 β"
            arg_type = Float64
            default = 0.5
        "--nsteps"
            help = "Monte Carlo step (MCS) の回数"
            arg_type = Int
            default = 1000
    end

    parsed_args = parse_args(s)

    L       = parsed_args["L"]
    beta    = parsed_args["beta"]
    n_steps = parsed_args["nsteps"]
    J       = 1.0

    println("2次元イジングモデル（メトロポリス法）: MCIsing2D を使用")
    println("L = $L, beta = $beta, J = $J, n_steps = $n_steps でシミュレーションを開始します。")

    sys = init_ising_system(L; beta=beta, J=J)

    println("初期状態の物理量:")
    println("E = ", energy(sys))
    println("m = ", mean_magnetization(sys))

    for step in 1:n_steps
        metropolis_step!(sys)
        if step % 100 == 0 || step == 1
            M = total_magnetization(sys)
            m = mean_magnetization(sys)
            E = energy(sys)
            println("step = $(step), M = $(M), m = $(m), E = $(E)")
        end
    end

    println("シミュレーション終了。最終状態の物理量:")
    println("E = ", energy(sys))
    println("m = ", mean_magnetization(sys))
end
