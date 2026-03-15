terraform {
    backend "s3" {
        bucket = "tf-state-lab3-falkovska-anastasiia-10"
        = "env/dev/var-10.tfstate" key
        region = "eu-central-1"
        encrypt = true
        use_lockfile = true
    }
}