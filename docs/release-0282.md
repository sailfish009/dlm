# DLM 0.0282 — Lisp 레벨 전처리와 transformer 연동 설계

질문 두 개에 대한 답입니다. (1) Maru(Lisp) 레벨에서 데이터를 기계적 공리 발견에 유리하게
전처리할 수 있는가. (2) 그것을 하부의 변형 transformer(Maru/LLVM IR)와 어떻게 잇는가.

## 1. Lisp 레벨 전처리 — 실행 결과

`experiments/maru_preprocess_0282/`는 0.0281의 웹 인과 사실 265개를 S-expr로 받아
Maru에서 직접 정규화·공리 발견·커널 검증을 수행합니다.

```bash
./maru-compiler src/maru/boot.l src/dlm/logic.l src/dlm/infer.l src/dlm/deduce.l \
  src/dlm/fragment.l src/dlm/assemble.l src/dlm/match.l src/dlm/typed.l src/dlm/proof.l \
  src/dlm/synth.l src/dlm/basis.l src/dlm/axiom.l src/dlm/axiom-graph.l src/dlm/dtir.l \
  src/dlm/mlir.l src/dlm/graph-ir.l src/dlm/nl.l \
  experiments/maru_preprocess_0282/data/web_facts.l \
  experiments/maru_preprocess_0282/data/norm.l
```

```text
MARU-PREPROCESS
facts_raw=265      facts_canon=265     facts_unique=262
alias_rules=187    defeasible_axioms=8
closure_with_aliases=265   closure_status=complete
ALIAS-CLOSURE-PRESERVED    compression=3
canon_new_forms=0
```

### 무엇을 하는가

```text
① 문자열 정규화   : 소문자, 관사 제거, 단수화(nl-singular), 동의어 사전(데이터)
② 사실 정규화     : cause(x,y) → cause(canon(x),canon(y)), 원 표기 보존
③ 별칭 공리 합성  : cause(cx,Y) :- cause(ox,Y),  cause(X,cy) :- cause(X,oy)
④ 개연 공리 후보  : 같은 원인에 효과 ≥2 (지지도 기록) — 단정이 아니라 제안 층
⑤ 커널 검증       : l-close로 폐포, 별칭이 사실을 잃지 않는지 검사
```

### 측정된 사실 (정직)

- 별칭 공리 187개가 생성됐지만 **새로 만든 사실은 0개**(`canon_new_forms=0`)입니다.
  정규형이 이미 코퍼스에 존재하기 때문입니다. 즉 이 코퍼스의 변이는 **철자·굴절이 아니라
  어구(phrasing)** 입니다.
- 그래서 0281의 어휘 병목(`overlap=2/262`)은 **굴절 규칙으로 고칠 수 없습니다.** 의미 사전이
  필요하고, 현재 사전은 13항목으로 너무 작습니다.
- 커널 검증은 통과: 별칭 적용 후에도 폐포가 사실을 잃지 않았습니다(`complete`, 손실 0).

## 2. 왜 Lisp 레벨인가

```text
사실   (fact "f0001" (atom cause ("greenhouse gas" "global temperature")))
공리   (rule (atom cause (var X) (var Z)) ((atom cause (var X) (var Y)) ...))
```

- 사실·공리·규칙이 **같은 S-expr**이므로 정규화가 리스트 재작성입니다(별도 스키마 불필요).
- 통일(`l-unify-atom`)과 폐포(`l-close`)가 이미 있어, 합성한 공리를 **즉시 커널로 검증**합니다.
- 같은 표현이 그대로 특징 추출기로 들어가므로, 커널과 transformer가 **동일 중간표현**을 공유합니다.

## 3. transformer 연동 (설계 + 훅)

### 특징 스키마 (고정 순서·스케일)

| 벡터 | 필드 | 정의 |
|---|---|---|
| state | 1..7 | `nfacts/64`, `ngoals/8`, `closure_size/128`, `mean_support`, `strict_frac`, `depth_left/6`, `ncand/64` |
| candidate | 1..8 | `body_len/2`, `support_frac`, `head_is_goal`, `cost/2`, `prov_count/4`, `dist_to_goal/6`, `strict`, `alias_count/4` |

이 순서·스케일이 C 쪽 `state_features`/`cand_features`의 필드 순서와 **정확히 일치**해야 합니다.

### 훅 지점

```text
C(LLVM IR)  : experiments/proof_state_transformer_maru/src/pst.c
              state_features()/cand_features()가 위 스키마를 생산
Maru Q16    : experiments/proof_state_transformer_maru/maru/pst_infer.l + pst_run.l
              export된 가중치로 후보 점수 계산(고정소수점)
Lisp 전처리 : experiments/maru_preprocess_0282/data/norm.l
              정규화·공리 합성·커널 검증 후, 특징 계산에 필요한 카운트를 제공
```

### 패리티 게이트 (다음 버전에서 활성)

```text
1) 같은 fixture를 C와 Lisp에 넣는다
2) C: --dump 로 STATE/CF 행을 출력
3) Lisp: norm.l의 카운트로 동일 벡터를 계산
4) maxdiff < 1e-6 이면 PARITY-PASS, 아니면 필드 정의 불일치로 FAIL
```

현재 상태: **설계와 훅 위치까지 확정, 패리티 수치는 미측정**. 이유는 아래 경계 때문입니다.

## 4. 경계 (지금 연결하면 안 되는 것)

- 웹 인과 코퍼스는 **관계형(이항 술어)** 이고, 이 트리에서 Maru Q16 export는 **관계형 빌드를
  명시 거부**합니다. RELATOM은 CERT/BINDTOK/LIFTED/INTEGRAL/SYMGATE 포팅도 미완입니다.
- 따라서 패리티는 **단항 base fixture에서 먼저** 성립시켜야 하고, 그 다음 관계형으로 포팅해야
  합니다. 순서를 뒤집으면 "export 거부"와 "특징 불일치"가 섞여 원인 판별이 불가능해집니다.
- Lisp 전처리는 현재 **정규화·공리 합성·커널 검증**까지입니다. transformer 점수 계산은 아직
  C 쪽에서만 일어납니다.

## 게이트 (`verify_prep0282.sh` → `V0282-LISPPREP-PASS`)

```text
RUN            Maru에서 전처리 드라이버 실행(출력 파싱)
DETERMINISM    두 실행 출력 동일
KERNEL         ALIAS-CLOSURE-PRESERVED (폐포가 사실을 잃지 않음)
COUNTS         facts_raw/facts_unique/alias_rules/defeasible_axioms 보고
BRIDGE         문서에 특징 스키마(8필드)와 훅 3개가 명시
DOC            문서 위생
V0282-LISPPREP-PASS
```
