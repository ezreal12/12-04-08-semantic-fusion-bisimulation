# 12-04-08 — Semantic Fusion Bisimulation Local Verification Schema

`Last updated: 2026-12-20`

> **Fork note**: 이 저장소는 `harness-core-research` 저장소의 원본 디렉터리(`projects/cool/12-04-08-semantic-fusion-bisimulation/`, main 브랜치 commit `2360138`)에서 2026-09-10에 수정 없이 사본 복사된 문서 묶음을 기반으로 합니다. 이후 별도 저장소로 분리되어 `research-loop`의 `sf-bisim-v02` 브랜치(commit `707a6ab`, Wave 8 수정)와 OpenCode skill(`.opencode/skills/sf-bisim/`)이 반영되었습니다. 원문 핵심과 출처 표기는 보존합니다.

분산 멀티에이전트 환경에서 각 에이전트가 자기 시야의 로컬 규칙(local rule)만 검증해도 전체 시스템의 safety/liveness가 보장됨을 bisimulation(동형 사상)으로 정형화하는 로컬 검증 스키마와 PowerShell 5.1 기반 로컬 검증기입니다.

Zaichyk 2026 논문 *Semantic Fusion: Verifiable Alignment in Decentralized Multi-Agent Systems* (arXiv:2601.12580)의 정리를 바탕으로, typed trace envelope과 signed audit envelope으로 감싸 서로 다른 하네스에서도 결정론적으로 재생·검증하는 것을 목표로 합니다.

## 주요 기능 / 용도

- **Simulator**: N개 에이전트가 각자의 슬라이스에서 제안한 업데이트를 로컬 규칙·ontology로 검증하고 전역 메모리에 누적하는 `subject/run.ps1` (deterministic/probabilistic, clean/failure 모드).
- **Eval judge**: `eval/run.ps1`이 `subject/output.txt`를 읽어 `aux`, `aux2`, `metric`을 출력.
- **ASCII 요약**: `subject/visualize.ps1`이 실행 결과와 HMAC 체인 무결성(OK/MISMATCH)을 출력.
- **Paper-faithful probes**: `subject/probe-*.ps1` 모음 — Thm 5.13 stuttering bisimulation, Thm 5.21 pLTS coupling, Thm 5.25 validator multiplicity, Thm 5.28 geometric-tail, Prop 5.4 failure containment, SAR 시나리오, comm-overhead 등.
- **OpenCode skill `sf-bisim`**: `.opencode/skills/sf-bisim/`의 `SKILL.md`, `setup.ps1`, `probes/bisimulation-test.ps1`.
- **연구·표준 문서**: `research/`, `scope.md`, `SUMMARY.md`, `HANDOFF.md`, `v02-implementation/STANDARD_ARTIFACT_DRAFT.md`.

## 사용법 / 실행 방법

모든 스크립트는 Windows PowerShell 5.1 기준이며 `powershell -NoProfile -ExecutionPolicy Bypass -File <path>`로 실행합니다. `experiments/sf-bisim-local-verifier/`가 Wave 8 수정본이고, `_load-lib.ps1` 주석에 따르면 `v02-implementation/`은 Wave 8 이전 상태입니다.

```powershell
# experiments/sf-bisim-local-verifier 기준 (기본: 10 agents x 10 runs x 30 ticks, alternating, seed=42)
cd experiments/sf-bisim-local-verifier
powershell -NoProfile -ExecutionPolicy Bypass -File subject/run.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File eval/run.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File subject/visualize.ps1
```

`subject/run.ps1`에서 확인된 주요 옵션:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File subject/run.ps1 -FailureMode clean
powershell -NoProfile -ExecutionPolicy Bypass -File subject/run.ps1 -FailureMode failure
powershell -NoProfile -ExecutionPolicy Bypass -File subject/run.ps1 -CommProb 0.9
powershell -NoProfile -ExecutionPolicy Bypass -File subject/run.ps1 -N 256
powershell -NoProfile -ExecutionPolicy Bypass -File subject/portability_audit.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File subject/scalability_bench.ps1
```

대표 probe(동일 디렉터리에서 실행):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File subject/probe-refactor.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File subject/probe-bisimulation.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File subject/probe-pLTS-coupling.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File subject/probe-validator-multiplicity.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File subject/probe-geom-tail.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File subject/probe-sar-scenario.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File subject/probe-comm-overhead.ps1
```

OpenCode skill 확인:

```powershell
. ".opencode/skills/sf-bisim/setup.ps1"
. ".opencode/skills/sf-bisim/probes/_load-lib.ps1"
```

`setup.ps1`은 `v02-implementation/subject/lib` 존재를 확인하지만, `_load-lib.ps1`은 `experiments/sf-bisim-local-verifier/subject/lib`를 로드합니다. `setup.ps1`의 로드 안내 문구와 실제 로드 경로가 다르므로 두 경로를 함께 확인해야 합니다.

## 핵심 개념

| 개념 | 정의 |
|---|---|
| **bisimulation (동형 사상)** | 두 시스템이 외부에서 봤을 때 행동을 구분할 수 없음을 증명하는 수학적 관계 |
| **Semantic Fusion** | 각 에이전트가 자기 시야만으로 검증을 마치면 전체 시스템도 같은 의미를 갖도록 융합하는 기법 |
| **local-global equivalence** | 개별 지점의 로컬 규칙 검증이 통과하면 전체 시스템도 같은 안전성을 갖는 성질 |
| **safety / liveness** | 시스템이 나쁜 상태에 들어가지 않는 보장 / 시스템이 언젠가 진전을 이룬다는 보장 |

매니페스트 스키마(`research/manifest-entry.md`): `schema: local-global projection`, `inputs: [scoped_event, local_rule, signature]`, `outputs: [safety, liveness, bisimulation_witness, global_envelope]`, `modes: [deterministic, probabilistic]`.

## 저장소 구조

```text
12-04-08-semantic-fusion-bisimulation/
├── README.md                 # 이 문서
├── AGENTS.md                 # 5-cycle 적대적 검증 교훈 규칙
├── HANDOFF.md / SUMMARY.md / scope.md
├── research/                 # 카테고리 메타·개념·매니페스트 출처 발췌
├── v02-implementation/       # v0.2.1/v0.3.0 구현 및 문서, eval/, subject/lib/, probe-*
├── experiments/
│   └── sf-bisim-local-verifier/  # Wave 8 수정본, subject/lib/, probe-*, tests/
└── .opencode/
    └── skills/sf-bisim/      # SKILL.md, setup.ps1, probes/bisimulation-test.ps1
```

## 요구사항 / 주의사항

- **PowerShell 5.1** 기준 스크립트이며 `powershell -NoProfile -ExecutionPolicy Bypass -File <path>`로 실행합니다.
- 이 구현은 Zaichyk의 bisimulation 정리에 대한 **경험적 모사(mimic)**이며 bisimilarity 관계의 형식 검증기(formal verifier)가 아닙니다(`experiments/sf-bisim-local-verifier/QUICKSTART.md`).
- v0.3.0 문서가 밝힌 정직한 한계: PCTL* 명시적 checker는 stub(`Cor 5.22` 근거), 12-cell ontology 단순화로 SAR 시나리오의 수치가 논문과 다름, snapshot timing 구조 이슈로 Thm 5.13 probe가 논문의 `0/250`과 다른 위반 수를 보임.
- 원 논문의 250-agent / 11,325 update 수치는 논문 측 실증이며 이 저장소의 로컬 시뮬레이터 결과와 동일하지 않습니다.
- 규제 매핑(EU AI Act·SOC2·ISO 42001 등)은 평가 대상이며 compliance 보장이 아닙니다(`scope.md`).
- 라이선스: 이 프로젝트의 원본 코드는 MIT License (`experiments/sf-bisim-local-verifier/LICENSE`, `v02-implementation/LICENSE`).

## 원본 출처 (Attribution)

원본 사본은 다음에서 발췌되었습니다.

| 출처 파일 | 내용 |
|---|---|
| `research/trend-research/_development_assessment/CRITERIA.md` | D항 정의 |
| `research/trend-research/_skill_assessment/manifest_v1.json` | `id: "12-4-8"` 항목 |
| `research/trend-research/_skill_assessment/per_category/cat12_meta.json` | `projects[1]` 의존성 그래프 |
| `research/trend-research/_skill_assessment/per_project/cat12_projects.json` | `projects[1]` assessment |
| `research/trend-research/_development_assessment/cat/cat12-development-feasibility.md` | `### 12-4-8` 절 (D분류) |
| `research/trend-research/_concepts_descriptions/cat12.json` | 개념 설명 |
| `research/trend-research/_projects_descriptions/cat12.json` | 프로젝트 설명 |

의존성: `12-1-0` (role provenance, S) → `12-4-8` → `cat13-signed-envelope`, `cat09-decentralized-audit`, `cat14-cross-harness-bisim`.

관련 표준 문서 참조: `docs/development-plan.md` v4.2, `docs/math-spec.md` v1.0, `docs/document-plan.md` v1.2, `docs/e2e-adversarial-test-plan.md` v1.0.1, `docs/implementation-guide.md` v1.0 (원본 배포 트리 기준).
