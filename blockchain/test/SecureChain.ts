import { expect } from "chai";
import { network } from "hardhat";

const { ethers } = await network.create();

describe("SecureChain", function () {
  async function deploy() {
    const chain = await ethers.deployContract("SecureChain");
    await chain.createProduct("P001", "Huile d'olive", "Fabricant A", "Sfax");
    return chain;
  }

  it("creates and reads a product", async function () {
    const chain = await deploy();
    const product = await chain.getProduct("P001");
    expect(product.exists).to.equal(true);
    expect(product.origin).to.equal("Sfax");
  });

  it("says when a code is unknown", async function () {
    const chain = await deploy();
    expect((await chain.getProduct("XXX")).exists).to.equal(false);
  });

  it("refuses a duplicate code", async function () {
    const chain = await deploy();
    await expect(
      chain.createProduct("P001", "Copie", "B", "Tunis"),
    ).to.be.revertedWith("Product already exists");
  });

  it("keeps steps in order, even with an older date", async function () {
    const chain = await deploy();
    await chain.addStep("P001", "fabricant", "Fabricant A", "Sfax", 2000);
    await chain.addStep("P001", "fournisseur", "Fournisseur B", "Tunis", 1000);
    const steps = await chain.getSteps("P001");
    expect(steps.length).to.equal(2);
    expect(steps[1].role).to.equal("fournisseur");
    expect(steps[1].date).to.equal(1000n);
  });

  it("refuses writes from another account", async function () {
    const chain = await deploy();
    const [, stranger] = await ethers.getSigners();
    await expect(
      chain.connect(stranger).addStep("P001", "x", "x", "x", 1),
    ).to.be.revertedWith("Not authorized");
  });
});