resource "aws_key_pair" "deployer" {
  public_key = var.public_key
  key_name = "${var.environment}-t-sample-key"
}

// NATインスタンスのEC2リソースを作成する
resource "aws_instance" "nat_instance" {
  ami           = "ami-073168bed2a7a5ee2" # 最新のNATインスタンスAMI IDを指定
  instance_type = "t4g.micro"
  subnet_id     = var.public_subnet_id
  vpc_security_group_ids = [var.nat_instance_sg_id]
  associate_public_ip_address = true
  source_dest_check = false
  key_name               = aws_key_pair.deployer.key_name
  user_data              = <<-EOF
                            #!/bin/bash
                            sudo sysctl -w net.ipv4.ip_forward=1 | sudo tee -a /etc/sysctl.conf
                            sudo yum install -y iptables-services
                            sudo /sbin/iptables -t nat -A POSTROUTING -o ens5 -j MASQUERADE
                            sudo service iptables save
                            sudo systemctl enable iptables
                            sudo systemctl start iptables
                          EOF
  tags = {
    Name = "${var.environment}-nat-instance"
  }
}
// NATインスタンス用のElastic IPを作成する
resource "aws_eip" "nat_eip" {
  count = var.environment == "staging" ? 1 : 0
  tags = {
    Name = "${var.environment}-nat-eip"
  }
}

// Elastic IPをNATインスタンスにアタッチするためのリソース
resource "aws_eip_association" "nat_eip_attach" {
  instance_id   = aws_instance.nat_instance.id
  allocation_id = var.environment == "staging" ? var.nlb_eip_az_a_id : var.nlb_eip_az_c_id
}