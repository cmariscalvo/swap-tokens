//SPDX-License.-Identifier: MIT
pragma solidity 0.8.24;

import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/utils/SafeERC20.sol";
import "../lib/forge-std/src/Test.sol";
import "../src/SwapApp.sol";
import "forge-std/console.sol";


contract SwapAppTest is Test{
    SwapApp public swapApp;
    address public user = 0x2Df1c51E09aECF9cacB7bc98cB1742757f163dF7; // A user on Arbitrum Mainnet with USDC
    address public USDCAddress = 0xaf88d065e77c8cC2239327C5EDb3A432268e5831; //USDC on Arbitrum Mainnet
    address public DAIAddress = 0xDA10009cBd5D07dd0CeCc66161FC93D7c9000da1; //DAI on Arbitrum Mainnet
    address public V2Router02Address = 0x4752ba5DBc23f44D87826276BF6Fd6b1C372aD24; // Uniswap V2 Router02 on Arbitrum Mainnet

    function setUp() public {
        swapApp = new SwapApp(V2Router02Address);
    }

    function testRouterAddressCorrectlySetUp() public {
        assertEq(swapApp.V2Router02Address(), V2Router02Address);
    }

    function testSwapTokens() public {
        vm.startPrank(user);

        uint256 amountIn = 10 * 10 ** 8; // 1000 USDC with 8 decimals
        uint256 amountOutMin = 9.7 * 10 ** 18; // Expect at least 990 DAI with 18 decimals
        address[] memory path = new address[](2);
        path[0] = USDCAddress;
        path[1] = DAIAddress;
        uint256 deadline =  1771257484 + 1 days ; //block.timestamp + 1 hours; esto no se puede hacer porque siempre se cumpliria


        // Approve the SwapApp to spend USDC on behalf of the test contract
        IERC20(USDCAddress).approve(address(swapApp), amountIn);

        uint256 daiBalanceBefore = IERC20(DAIAddress).balanceOf(user);
        uint256 usdcBalanceBefore = IERC20(USDCAddress).balanceOf(user);
        // Call the swap function
        swapApp.swapTokens(amountIn, amountOutMin, path, deadline);

        // Check the DAI balance of the test contract after the swap
        uint256 daiBalanceAfter = IERC20(DAIAddress).balanceOf(user);
        uint256 usdcBalanceAfter = IERC20(USDCAddress).balanceOf(user);
        assertTrue(daiBalanceAfter - daiBalanceBefore >= amountOutMin, "Received less DAI than expected");
        }
    }


    