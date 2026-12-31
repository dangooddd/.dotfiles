# LLM Library

## End-to-end knowledge

- [ ] [Cameron D. Wolfe blog about LLM](https://cameronrwolfe.substack.com/archive?sort=new)

## GPU Efficiency

- [ ] [Deep dive into collectives on GPU/TPU](https://www.aleksagordic.com/blog/collective-operations)
- [ ] [Ultra deep dive into GPU architectures](https://modal.com/gpu-glossary)
- [ ] [Demystifying NCCL](https://arxiv.org/pdf/2507.04786)
- [x] [NCCL Deep Dive: From P2P/CUMEM to torchrun Init](https://supercharleszhu.github.io/posts/2026-04-10-00/)
- [x] [About all-reduce, reduce-scatter and all-gather](https://andrew.gibiansky.com/blog/machine-learning/baidu-allreduce/)

## Training Efficiency

- [ ] [Deepseek EP implementation](https://github.com/deepseek-ai/DeepEP)
- [ ] [HF Ultrascale Playbook about efficiency](https://nanotron-ultrascale-playbook.static.hf.space/index.html)
  - [x] DP, TP, PP and CP
  - [ ] EP and summary on 5D parallelism
  - [ ] GPU dive-in: fusing, threading and mixing
- [x] [ZeRO original paper](https://arxiv.org/abs/1910.02054)
  - [x] ZeRO-1/2 understanding
  - [ ] ZeRO-3 understanding
  - [ ] ZeRO-R understanding
- [x] [Megatron-LM paper about 3D parallelism: DP, TP and PP](https://arxiv.org/abs/1909.08053)
- [x] [TorchTitan paper about 4D (without EP) parallelism](https://arxiv.org/abs/2410.06511)

## Inference Efficiency

- [x] [Continious batching HF blogpost](https://huggingface.co/blog/continuous_batching)
- [x] [Asynchronous batching HF blogpost](https://huggingface.co/blog/continuous_async)
- [x] [Flash Attenion original paper](https://arxiv.org/abs/2205.14135)

## Optimization methods

- [ ] [About Muon optimizer with theory](https://kellerjordan.github.io/posts/muon/)
- [ ] [Comparing different optimizers](https://arxiv.org/pdf/2509.01440)

## LLM Architectures

- [ ] [Architectures Overview Dashboard](https://sebastianraschka.com/llm-architecture-gallery/)
- [ ] [DeepSeek MLA Attention](https://arxiv.org/pdf/2405.04434)
- [ ] [Switch Transformer, foundational paper about MoE](https://arxiv.org/pdf/2101.03961)
- [ ] [About positional encodings](https://habr.com/ru/articles/780116/)
- [x] [Auxiliary-Loss-Free load balancing for MoE](https://arxiv.org/abs/2408.15664)
- [x] [About MoE with visualizations](https://newsletter.maartengrootendorst.com/p/a-visual-guide-to-mixture-of-experts)
- [x] [YaRN, RoPE context extension](https://arxiv.org/abs/2309.00071)

## Pretraining and datasets

- [ ] [HF FineWeb blogpost](https://huggingface.co/spaces/HuggingFaceFW/blogpost-fineweb-v1)
- [ ] [Transformer Circuits thread](https://transformer-circuits.pub/)
  - [x] A Mathematical Framework for Transformer Circuits
  - [x] In-Context Learning and Induction Heads
  - [ ] Toy Models of Superposition
  - [ ] Towards Monosemanticity: Decomposing Language Models With Dictionary Learning
  - [ ] Circuit Tracing: Revealing Computational Graphs in Language Models

## RL theory and algorithms

- [ ] [And RLVR book](https://rlvrbook.com/)
- [ ] [Another BIG blog about RL in LLM](https://cameronrwolfe.substack.com/p/llm-rl)
- [ ] [TRPO, ratios introduction](https://arxiv.org/abs/1502.05477)
- [ ] [PPO, classic RL loss](https://arxiv.org/abs/1707.06347)
- [ ] [MOPD, Multi-Teacher On-Policy Distillation](https://arxiv.org/abs/2606.30406)
  - [x] Read the paper once for general understanding
  - [ ] Read paper after basic RL theory studying
- [ ] [RLFH book and RL basics for LLM](https://rlhfbook.com/)
  - [x] §1-5, Intro, Reward Modeling
  - [ ] §6-x, RL methods in LLM
- [x] [OpenAI SpinningUp, classic RL theory foundation](https://spinningup.openai.com/en/latest/spinningup/rl_intro.html)

## Tech Reports

- [x] [DeepSeek-V4.1-Flash](https://arxiv.org/abs/2609.19969)
- [x] [MiniMax-M4](https://arxiv.org/html/2612.11484v1)
- [ ] [GigaChat-4](https://giga.chat/blog/en/posts/gigachat-4-tech-report)

## Useful code examples

- [MoE implementation with distributed support](https://github.com/junfanz1/MoE-Mixture-of-Experts-in-PyTorch/)
- [PyTorch optimizer from scratch](https://medium.com/@yehyafarhat_3213/how-to-build-your-own-custom-optimizer-in-pytorch-step-by-step-58fbe987cfae)
