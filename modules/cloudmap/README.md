# AWS Cloud Map Module

このモジュールは、AWS Cloud Map（Service Discovery）を使用してマイクロサービス間のサービス発見と名前解決を提供するためのTerraformモジュールです。
t-hpサービス、t-sampleサービス、t-pocketサービスで使用されるECSサービス間の動的な接続管理を想定して設計されています。

## 機能

- プライベートDNS名前空間の作成
- ECSサービス用のサービス発見設定
- VPC内でのサービス間通信最適化
- ヘルスチェック連携
- 複数サービス・複数環境対応
- 動的エンドポイント管理
- DNSベースのロードバランシング

## アーキテクチャ

### Service Discovery アーキテクチャ
```
┌───────────────────────────────────────────────────────────────┐
│                    AWS Cloud Map                              │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │              Private DNS Namespace                       │ │
│  │                                                          │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │          t-sample Services                          │ │ │
│  │  │                                                     │ │ │
│  │  │ Namespace: staging.t-sample.internal                │ │ │
│  │  │            production.t-sample.internal             │ │ │
│  │  │                                                     │ │ │
│  │  │ • staging-app-service.staging.t-sample.internal     │ │ │
│  │  │ • production-app-service.production.t-sample.int... │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  │                                                          │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │          t-pocket Services                          │ │ │
│  │  │                                                     │ │ │
│  │  │ Namespace: staging.t-pocket.internal                │ │ │
│  │  │            production.t-pocket.internal             │ │ │
│  │  │                                                     │ │ │
│  │  │ • staging-t-pocket-service.staging.t-pocket.int...  │ │ │
│  │  │ • production-t-pocket-service.production.t-poc...   │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  │                                                          │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │           t-hp Services (Staging Only)              │ │ │
│  │  │                                                     │ │ │
│  │  │ Namespace: staging.t-hp.internal                    │ │ │
│  │  │                                                     │ │ │
│  │  │ • staging-t-hp-app-service.staging.t-hp.internal    │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌──────────────────────────────────────────────────────────────┐
│                      VPC DNS Resolution                      │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │                    Route 53 Resolver                    │ │
│  │                                                         │ │
│  │ • DNS queries for *.internal domains                    │ │
│  │ • Automatic service endpoint resolution                 │ │
│  │ • TTL: 60 seconds for fast failover                     │ │
│  │ • A records pointing to ECS task IPs                    │ │
│  └─────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────┘
```

### ECS Service Discovery統合
```
┌───────────────────────────────────────────────────────────────┐
│                  ECS Service Integration                      │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                    ECS Cluster                           │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │                  ECS Services                       │ │ │
│  │  │                                                     │ │ │
│  │  │  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐    │ │ │
│  │  │  │    App      │ │   t-pocket  │ │    t-hp     │    │ │ │
│  │  │  │   Service   │ │   Service   │ │   Service   │    │ │ │
│  │  │  │             │ │             │ │ (Staging)   │    │ │ │
│  │  │  │ Tasks: 2-10 │ │ Tasks: 1-5  │ │ Tasks: 1-3  │    │ │ │
│  │  │  │ Port: 80    │ │ Port: 80    │ │ Port: 80    │    │ │ │
│  │  │  └─────────────┘ └─────────────┘ └─────────────┘    │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                │                              │
│                                ▼ Register/Deregister          │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │               Service Discovery Records                  │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │                DNS Records                          │ │ │
│  │  │                                                     │ │ │
│  │  │ app-service.staging.t-sample.internal               │ │ │
│  │  │ ├─ 10.0.1.100 (Task 1)                              │ │ │
│  │  │ ├─ 10.0.2.200 (Task 2)                              │ │ │
│  │  │ └─ 10.0.1.150 (Task 3)                              │ │ │
│  │  │                                                     │ │ │
│  │  │ t-pocket-service.staging.t-pocket.internal          │ │ │
│  │  │ ├─ 10.0.1.101 (Task 1)                              │ │ │
│  │  │ └─ 10.0.2.201 (Task 2)                              │ │ │
│  │  │                                                     │ │ │
│  │  │ t-hp-app-service.staging.t-hp.internal              │ │ │
│  │  │ └─ 10.0.1.102 (Task 1)                              │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────┘
```

### Service-to-Service通信フロー
```
┌───────────────────────────────────────────────────────────────┐
│                Service Communication Flow                     │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                   Client Service                         │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │            Application Code                         │ │ │
│  │  │                                                     │ │ │
│  │  │ const response = await fetch(                       │ │ │
│  │  │   'http://api-service.staging.t-sample.internal'    │ │ │
│  │  │ );                                                  │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                │                              │
│                                ▼ DNS Resolution               │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                Route 53 Resolver                         │ │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │              DNS Query Process                      │ │ │
│  │  │                                                     │ │ │
│  │  │ 1. Query: api-service.staging.t-sample.internal     │ │ │
│  │  │ 2. Check: Cloud Map service registry                │ │ │
│  │  │ 3. Return: Healthy task IP addresses                │ │ │
│  │  │ 4. TTL: 60 seconds                                  │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
│                                │                              │
│                                ▼ Load Balanced Connection     │
│  ┌──────────────────────────────────────────────────────────┐ │
│  │                  Target Service                          │  │
│  │  ┌─────────────────────────────────────────────────────┐ │ │
│  │  │             ECS Tasks Pool                          │ │ │
│  │  │                                                     │ │ │
│  │  │ Task 1: 10.0.1.100:80  ← Connection                 │ │ │
│  │  │ Task 2: 10.0.2.200:80                               │ │ │
│  │  │ Task 3: 10.0.1.150:80                               │ │ │
│  │  └─────────────────────────────────────────────────────┘ │ │
│  └──────────────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────┘
```

## 使用方法

### 基本的な使用例

#### Production環境
```hcl
module "cloudmap" {
  source = "../../modules/cloudmap"

  environment = "production"
  vpc_name    = "${var.environment}-vpc"
  
  # t-sample サービス設定
  app_name                 = "t-sample"
  ecs_service_name__app    = "app-service"
  
  # t-pocket サービス設定
  t_pocket_app_name                = "t-pocket"
  ecs_service_name__t_pocket_app   = "t-pocket-service"
  
  # t-hp サービス設定（productionでは無効）
  t_hp_app_name = "t-hp"
  
  deploy_flg = true
}
```

#### Staging環境
```hcl
module "cloudmap" {
  source = "../../modules/cloudmap"

  environment = "staging"
  vpc_name    = "${var.environment}-vpc"
  
  # t-sample サービス設定
  app_name                 = "t-sample"
  ecs_service_name__app    = "app-service"
  
  # t-pocket サービス設定
  t_pocket_app_name                = "t-pocket"
  ecs_service_name__t_pocket_app   = "t-pocket-service"
  
  # t-hp サービス設定（stagingで有効）
  t_hp_app_name = "t-hp"
  
  deploy_flg = true
}
```

### ECS Service での Service Discovery 設定例

```hcl
resource "aws_ecs_service" "app_service" {
  name            = "${var.environment}-app-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.app.arn
  desired_count   = 2

  # Service Discovery 設定
  service_registries {
    registry_arn = module.cloudmap.discovery_service_arn
  }

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [aws_security_group.ecs_app.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.app.arn
    container_name   = "app"
    container_port   = 80
  }
}
```

### Application での Service Discovery 利用例

#### Node.js での実装
```javascript
// Service-to-Service 通信の例
class ServiceDiscoveryClient {
    constructor(environment = 'staging') {
        this.environment = environment;
        this.baseUrl = `${environment}.t-sample.internal`;
    }

    async callApiService(path, options = {}) {
        const url = `http://app-service.${this.baseUrl}${path}`;
        
        try {
            const response = await fetch(url, {
                timeout: 10000,
                ...options
            });
            
            if (!response.ok) {
                throw new Error(`HTTP ${response.status}: ${response.statusText}`);
            }
            
            return await response.json();
        } catch (error) {
            console.error(`Service call failed to ${url}:`, error);
            throw error;
        }
    }

    async callTPocketService(endpoint, data = {}) {
        const url = `http://${this.environment}-t-pocket-service.${this.environment}.t-pocket.internal${endpoint}`;
        
        return await this.makeRequest(url, data);
    }

    async callTHpService(endpoint, data = {}) {
        if (this.environment !== 'staging') {
            throw new Error('t-hp service is only available in staging environment');
        }
        
        const url = `http://${this.environment}-t-hp-app-service.${this.environment}.t-hp.internal${endpoint}`;
        
        return await this.makeRequest(url, data);
    }

    async makeRequest(url, data, method = 'GET') {
        const options = {
            method,
            headers: {
                'Content-Type': 'application/json',
                'User-Agent': 'ServiceDiscoveryClient/1.0'
            },
            timeout: 30000
        };

        if (method === 'POST' && data) {
            options.body = JSON.stringify(data);
        }

        const response = await fetch(url, options);
        return await response.json();
    }
}

// 使用例
const serviceClient = new ServiceDiscoveryClient(process.env.ENVIRONMENT);

// 同一サービス内の API 呼び出し
const userData = await serviceClient.callApiService('/api/users/123');

// t-pocket サービスの API 呼び出し
const pocketData = await serviceClient.callTPocketService('/api/pocket/data', {
    userId: 123
});

// t-hp サービスの API 呼び出し（staging のみ）
if (process.env.ENVIRONMENT === 'staging') {
    const hpData = await serviceClient.callTHpService('/api/hp/status');
}
```

#### Python での実装
```python
import aiohttp
import asyncio
import logging
from typing import Dict, Any, Optional

class ServiceDiscoveryClient:
    def __init__(self, environment: str = 'staging'):
        self.environment = environment
        self.base_url = f"{environment}.t-sample.internal"
        self.timeout = aiohttp.ClientTimeout(total=30)
        self.logger = logging.getLogger(__name__)

    async def call_api_service(self, path: str, method: str = 'GET', 
                              data: Optional[Dict] = None) -> Dict[str, Any]:
        """App Service API呼び出し"""
        url = f"http://{self.environment}-app-service.{self.base_url}{path}"
        return await self._make_request(url, method, data)

    async def call_t_pocket_service(self, endpoint: str, method: str = 'GET',
                                   data: Optional[Dict] = None) -> Dict[str, Any]:
        """t-pocket Service API呼び出し"""
        url = f"http://{self.environment}-t-pocket-service.{self.environment}.t-pocket.internal{endpoint}"
        return await self._make_request(url, method, data)

    async def call_t_hp_service(self, endpoint: str, method: str = 'GET',
                               data: Optional[Dict] = None) -> Dict[str, Any]:
        """t-hp Service API呼び出し（staging環境のみ）"""
        if self.environment != 'staging':
            raise ValueError('t-hp service is only available in staging environment')
        
        url = f"http://{self.environment}-t-hp-app-service.{self.environment}.t-hp.internal{endpoint}"
        return await self._make_request(url, method, data)

    async def _make_request(self, url: str, method: str, data: Optional[Dict]) -> Dict[str, Any]:
        """HTTP リクエスト実行"""
        async with aiohttp.ClientSession(timeout=self.timeout) as session:
            kwargs = {
                'headers': {
                    'Content-Type': 'application/json',
                    'User-Agent': 'ServiceDiscoveryClient/1.0'
                }
            }
            
            if data and method in ['POST', 'PUT', 'PATCH']:
                kwargs['json'] = data
            elif data and method == 'GET':
                kwargs['params'] = data

            try:
                async with session.request(method, url, **kwargs) as response:
                    response.raise_for_status()
                    return await response.json()
            except aiohttp.ClientError as e:
                self.logger.error(f"Request failed to {url}: {e}")
                raise

# 使用例
async def main():
    client = ServiceDiscoveryClient(environment='staging')
    
    # 複数サービス間の連携処理
    try:
        # メインサービスから情報取得
        user_data = await client.call_api_service('/api/users/123')
        
        # t-pocketサービスで関連データ取得
        pocket_data = await client.call_t_pocket_service(
            '/api/user_pockets', 
            method='GET', 
            data={'user_id': user_data['id']}
        )
        
        # t-hpサービスで処理実行（staging環境のみ）
        if client.environment == 'staging':
            hp_result = await client.call_t_hp_service(
                '/api/process',
                method='POST',
                data={
                    'user_id': user_data['id'],
                    'pocket_ids': [p['id'] for p in pocket_data]
                }
            )
            
        print("Service integration completed successfully")
        
    except Exception as e:
        logging.error(f"Service integration failed: {e}")

# 実行
asyncio.run(main())
```

### ヘルスチェック設定

```hcl
# ECS サービスでのヘルスチェック連携
resource "aws_ecs_service" "app_service" {
  # 他の設定...

  service_registries {
    registry_arn = module.cloudmap.discovery_service_arn
    
    # カスタムヘルスチェック設定
    container_name = "app"
    container_port = 80
  }

  # ELB ターゲットグループヘルスチェック
  health_check_grace_period_seconds = 60
}
```

## 入力変数

| 変数名 | 型 | デフォルト値 | 説明 |
|--------|----|-----------|----|
| `environment` | string | - | 環境名（staging, production） |
| `vpc_name` | string | - | VPC名（タグName値） |
| `app_name` | string | - | t-sampleアプリケーション名 |
| `ecs_service_name__app` | string | - | t-sample ECSサービス名 |
| `t_pocket_app_name` | string | - | t-pocketアプリケーション名 |
| `ecs_service_name__t_pocket_app` | string | - | t-pocket ECSサービス名 |
| `t_hp_app_name` | string | - | t-hpアプリケーション名 |
| `deploy_flg` | bool | `false` | デプロイフラグ |

## 出力値

| 出力名 | 説明 |
|--------|------|
| `discovery_service_namespace_id` | Service Discovery名前空間ID |
| `my_t_hp_service_arn` | t-hp Service Discovery サービスARN |
| `cloudmap_my_t_hp_app_service_arn` | t-hp アプリケーションサービスARN |

## セキュリティ機能

### VPC内通信の保護
- **プライベート名前空間**: VPC内部限定のDNS解決
- **セキュリティグループ連携**: サービス間通信の制御
- **ネットワーク分離**: パブリックアクセスの完全遮断

### IAM権限制御
```hcl
# ECS タスクロールでの Service Discovery 権限
data "aws_iam_policy_document" "ecs_service_discovery" {
  statement {
    effect = "Allow"
    actions = [
      "servicediscovery:DiscoverInstances",
      "servicediscovery:GetInstancesHealthStatus"
    ]
    resources = [
      module.cloudmap.discovery_service_namespace_id,
      "arn:aws:servicediscovery:${var.region}:${data.aws_caller_identity.current.account_id}:service/*"
    ]
  }
}
```

### DNS セキュリティ
```hcl
# Route 53 Resolver での DNS セキュリティ
resource "aws_route53_resolver_rule" "internal_dns" {
  domain_name          = "${var.environment}.${var.app_name}.internal"
  name                 = "${var.environment}-internal-dns-rule"
  rule_type           = "FORWARD"
  resolver_endpoint_id = aws_route53_resolver_endpoint.internal.id

  target_ip {
    ip = "169.254.169.253"  # VPC DNS resolver
  }
}
```

## パフォーマンス最適化

### DNS キャッシュ最適化
- **TTL設定**: 60秒の短い TTL でファストフェイルオーバー
- **DNS解決効率**: Route 53 Resolverの最適化
- **接続プーリング**: クライアント側での接続再利用

### 負荷分散の最適化
```javascript
// DNS ベースロードバランシングの改善
class OptimizedServiceClient {
    constructor(environment) {
        this.environment = environment;
        this.dnsCache = new Map();
        this.cacheTime = 30000; // 30秒キャッシュ
    }

    async resolveService(serviceName, namespace) {
        const key = `${serviceName}.${namespace}`;
        const cached = this.dnsCache.get(key);
        
        if (cached && Date.now() - cached.timestamp < this.cacheTime) {
            return cached.addresses;
        }

        try {
            const addresses = await this.dnsResolve(key);
            this.dnsCache.set(key, {
                addresses,
                timestamp: Date.now()
            });
            return addresses;
        } catch (error) {
            // フォールバック処理
            if (cached) {
                return cached.addresses;
            }
            throw error;
        }
    }

    async dnsResolve(hostname) {
        const dns = require('dns').promises;
        const result = await dns.resolve4(hostname);
        return result;
    }
}
```

### 接続プール管理
```python
import aiohttp
from aiohttp import ClientSession
from typing import Dict

class ConnectionPoolManager:
    def __init__(self):
        self.sessions: Dict[str, ClientSession] = {}
        
    async def get_session(self, service_name: str) -> ClientSession:
        """サービス別の接続プール取得"""
        if service_name not in self.sessions:
            connector = aiohttp.TCPConnector(
                limit=100,  # 接続プールサイズ
                limit_per_host=20,  # ホスト毎の接続数
                ttl_dns_cache=60,   # DNSキャッシュ時間
                use_dns_cache=True
            )
            
            self.sessions[service_name] = ClientSession(
                connector=connector,
                timeout=aiohttp.ClientTimeout(total=30)
            )
        
        return self.sessions[service_name]

    async def cleanup(self):
        """セッションのクリーンアップ"""
        for session in self.sessions.values():
            await session.close()
```

## 監視・アラート

### CloudWatch メトリクス

#### Service Discovery メトリクス
- **HealthyInstanceCount**: 正常なインスタンス数
- **UnhealthyInstanceCount**: 異常なインスタンス数
- **DnsQueryCount**: DNS クエリ数
- **DnsQueryLatency**: DNS 解決レイテンシ

#### アラーム設定例
```hcl
# サービスインスタンス異常アラーム
resource "aws_cloudwatch_metric_alarm" "service_unhealthy_instances" {
  alarm_name          = "${var.environment}-service-unhealthy-instances"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "UnhealthyInstanceCount"
  namespace           = "AWS/ServiceDiscovery"
  period              = "300"
  statistic           = "Average"
  threshold           = "0"
  alarm_description   = "Unhealthy service instances detected"

  dimensions = {
    ServiceName = aws_service_discovery_service.my_service.name
    NamespaceName = aws_service_discovery_private_dns_namespace.my_namespace.name
  }
}

# DNS 解決遅延アラーム
resource "aws_cloudwatch_metric_alarm" "dns_query_latency" {
  alarm_name          = "${var.environment}-dns-query-latency"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "3"
  metric_name         = "QueryLatency"
  namespace           = "AWS/Route53Resolver"
  period              = "300"
  statistic           = "Average"
  threshold           = "1000"  # 1秒
  alarm_description   = "DNS query latency is high"
}
```

### カスタムメトリクス収集
```python
import boto3
import time

class ServiceDiscoveryMetrics:
    def __init__(self, region='ap-northeast-1'):
        self.cloudwatch = boto3.client('cloudwatch', region_name=region)
        self.servicediscovery = boto3.client('servicediscovery', region_name=region)

    async def collect_service_metrics(self, service_id: str, service_name: str):
        """サービス固有のメトリクス収集"""
        try:
            # ヘルシーなインスタンス数を取得
            response = await self.servicediscovery.get_instances_health_status(
                ServiceId=service_id
            )
            
            healthy_count = sum(1 for status in response['Status'].values() 
                              if status['Status'] == 'SUCCESS')
            
            # CloudWatch にカスタムメトリクス送信
            await self.cloudwatch.put_metric_data(
                Namespace='CustomApp/ServiceDiscovery',
                MetricData=[
                    {
                        'MetricName': 'HealthyInstanceCount',
                        'Dimensions': [
                            {
                                'Name': 'ServiceName',
                                'Value': service_name
                            }
                        ],
                        'Value': healthy_count,
                        'Unit': 'Count',
                        'Timestamp': time.time()
                    }
                ]
            )
            
        except Exception as e:
            logging.error(f"Failed to collect metrics for {service_name}: {e}")
```

## コスト見積もり

### Cloud Map 料金体系

#### 基本料金
- **ホストゾーン**: $0.50/月/ホストゾーン
- **DNS クエリ**: $0.40/100万クエリ
- **ヘルスチェック**: $0.50/月/エンドポイント

### 環境別コスト見積もり

#### Production環境（3サービス）
- **ホストゾーン**: $1.50/月（3ゾーン）
- **DNS クエリ**: $4-8/月（100-200万クエリ）
- **ヘルスチェック**: $1.50/月（3エンドポイント）
- **合計**: 約$7-11/月

#### Staging環境（3サービス）
- **ホストゾーン**: $1.50/月（3ゾーン）
- **DNS クエリ**: $1-3/月（25-75万クエリ）
- **ヘルスチェック**: $1.50/月（3エンドポイント）
- **合計**: 約$4-6/月

### コスト最適化のヒント
1. **DNS キャッシュ**: クライアント側でのキャッシュ活用
2. **不要サービス削除**: 使用しないサービスの定期的な削除
3. **ヘルスチェック最適化**: 適切な間隔設定

## トラブルシューティング

### よくある問題と解決方法

#### 1. DNS 解決に失敗する
```bash
# DNS 解決テスト
nslookup staging-app-service.staging.t-sample.internal

# Route 53 設定確認
aws route53 list-hosted-zones
aws servicediscovery list-namespaces
```

#### 2. サービスが見つからない
```bash
# サービス一覧確認
aws servicediscovery list-services --filters Name=NAMESPACE_ID,Values=ns-xxxxxxxxx

# サービスインスタンス確認
aws servicediscovery list-instances --service-id srv-xxxxxxxxx
```

#### 3. ヘルスチェック失敗
```bash
# インスタンスヘルス確認
aws servicediscovery get-instances-health-status --service-id srv-xxxxxxxxx

# ECS サービス状態確認
aws ecs describe-services --cluster your-cluster --services your-service
```

#### 4. 接続タイムアウト
```javascript
// タイムアウト設定の改善
const client = new ServiceDiscoveryClient({
    timeout: 30000,        // 30秒タイムアウト
    retries: 3,            // 3回リトライ
    retryDelay: 1000       // 1秒待機
});
```

### デバッグツール

#### DNS 確認スクリプト
```bash
#!/bin/bash
# Service Discovery DNS 確認スクリプト

ENVIRONMENT=${1:-staging}
SERVICES=("app-service" "t-pocket-service" "t-hp-app-service")

for service in "${SERVICES[@]}"; do
    echo "Testing $service..."
    
    # DNS 解決テスト
    if nslookup ${service}.${ENVIRONMENT}.t-sample.internal > /dev/null 2>&1; then
        echo "✓ DNS resolution successful for $service"
        
        # 接続テスト
        if curl -s --connect-timeout 5 http://${service}.${ENVIRONMENT}.t-sample.internal/health > /dev/null; then
            echo "✓ Health check successful for $service"
        else
            echo "✗ Health check failed for $service"
        fi
    else
        echo "✗ DNS resolution failed for $service"
    fi
    echo ""
done
```

## ベストプラクティス

### サービス設計
1. **一意な名前**: サービス名の重複を避ける
2. **環境分離**: 環境ごとの完全な名前空間分離
3. **ヘルスチェック**: 適切なヘルスエンドポイント実装
4. **フェイルオーバー**: 複数インスタンスでの冗長化

### DNS 最適化
1. **短いTTL**: 障害時の迅速な切り替え
2. **キャッシュ戦略**: クライアント側での効率的なキャッシュ
3. **フォールバック**: DNS 失敗時の代替手段
4. **監視**: DNS 解決の継続的な監視

### セキュリティ
1. **プライベート名前空間**: VPC 内限定の名前解決
2. **IAM 権限**: 最小権限によるアクセス制御
3. **セキュリティグループ**: サービス間通信の制限
4. **暗号化**: TLS による通信暗号化

### 運用
1. **監視設定**: サービス可用性の継続監視
2. **ログ記録**: サービス間通信のログ取得
3. **テスト**: 定期的な疎通テスト実施
4. **ドキュメント**: サービス依存関係の文書化

## 関連リソース

### AWS Documentation
- [AWS Cloud Map Developer Guide](https://docs.aws.amazon.com/cloud-map/)
- [ECS Service Discovery](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/service-discovery.html)
- [Route 53 Resolver](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/resolver.html)

### Terraform Documentation
- [AWS Provider - Service Discovery](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/service_discovery_private_dns_namespace)
- [AWS Provider - ECS Service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_service)

### マイクロサービスパターン
- [Service Discovery Patterns](https://microservices.io/patterns/service-discovery.html)
- [Circuit Breaker Pattern](https://microservices.io/patterns/reliability/circuit-breaker.html)

### 監視・運用ツール
- [AWS X-Ray Service Map](https://docs.aws.amazon.com/xray/latest/devguide/xray-console-servicemap.html)
- [Container Insights](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/ContainerInsights.html)

## 更新履歴

| 日付 | バージョン | 変更内容 |
|------|-----------|----------|
| 2024-09-17 | 1.0.0 | 初回リリース - マルチサービス Service Discovery 対応 |