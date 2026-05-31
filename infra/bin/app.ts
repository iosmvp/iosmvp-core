#!/usr/bin/env node

import * as cdk from "aws-cdk-lib";
import { MvpBackendStack } from "../lib/mvp-backend-stack.js";

const app = new cdk.App();

new MvpBackendStack(app, "MvpBackendStack", {
  env: {
    account: process.env.CDK_DEFAULT_ACCOUNT,
    region: process.env.CDK_DEFAULT_REGION,
  },
});

