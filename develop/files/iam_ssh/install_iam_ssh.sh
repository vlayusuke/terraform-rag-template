#!/bin/bash

# This script is used to install the IAM SSH agent on the bastion host.
cd /
aws s3 cp s3://${bucket}/aws-ec2-ssh.conf /etc/

# This module is no longer maintained, but it is still used to set up the IAM SSH agent on the bastion host.
# This issue is logged at this project issue tracker: https://github.com/vlayusuke/terraform-rag-template/issues/662
git clone https://github.com/widdix/aws-ec2-ssh.git
cd aws-ec2-ssh

./install.sh
sh /opt/import_users.sh
